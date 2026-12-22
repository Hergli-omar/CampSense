import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_format_fr.dart';
import '../models/organizer_application.dart';
import '../models/stay.dart';
import '../models/user.dart';
import 'user_repository.dart';

/// SQLite implementation of [UserRepository].
/// Isolated database layer: To migrate to Firebase or a REST API,
/// implement [UserRepository] with a `FirebaseUserRepository` and swap
/// the dependency injection in `lib/app.dart`.
class SqliteUserRepository implements UserRepository {
  final AppDatabase _dbManager;

  SqliteUserRepository([AppDatabase? dbManager])
      : _dbManager = dbManager ?? AppDatabase.instance;

  Future<Database> get _db async => await _dbManager.database;

  @override
  Future<User?> getUserById(int id) async {
    final db = await _db;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  @override
  Future<User?> getUserByEmail(String email) async {
    final db = await _db;
    final results = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return User.fromMap(results.first);
  }

  @override
  Future<User> createUser(User user) async {
    final db = await _db;
    final id = await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return user.copyWith(id: id);
  }

  @override
  Future<int> updateUser(User user) async {
    final db = await _db;
    if (user.id == null) {
      throw ArgumentError('Cannot update user without a primary ID.');
    }
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  @override
  Future<int> deleteUser(int id) async {
    final db = await _db;
    final target = await getUserById(id);
    if (target != null && target.isAdmin) {
      final adminCountRows = await db.rawQuery(
        "SELECT COUNT(*) as cnt FROM users WHERE role = 'admin'",
      );
      final adminCount = Sqflite.firstIntValue(adminCountRows) ?? 0;
      if (adminCount <= 1) {
        throw const SecurityException(
          'Cannot delete the last administrator account.',
        );
      }
    }
    // Foreign key ON DELETE CASCADE automatically removes user-owned rows
    // (stays, organizer_applications) while PRAGMA foreign_keys = ON is active.
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<bool> emailExists(String email, {int? excludeUserId}) async {
    final db = await _db;
    List<Map<String, dynamic>> results;
    if (excludeUserId != null) {
      results = await db.query(
        'users',
        columns: ['id'],
        where: 'LOWER(email) = ? AND id != ?',
        whereArgs: [email.trim().toLowerCase(), excludeUserId],
        limit: 1,
      );
    } else {
      results = await db.query(
        'users',
        columns: ['id'],
        where: 'LOWER(email) = ?',
        whereArgs: [email.trim().toLowerCase()],
        limit: 1,
      );
    }
    return results.isNotEmpty;
  }

  @override
  Future<bool> phoneExists(String phoneE164, {int? excludeUserId}) async {
    final normalized = phoneE164.trim();
    if (normalized.isEmpty) return false;
    final db = await _db;
    List<Map<String, dynamic>> results;
    if (excludeUserId != null) {
      results = await db.query(
        'users',
        columns: ['id'],
        where: 'phone = ? AND id != ?',
        whereArgs: [normalized, excludeUserId],
        limit: 1,
      );
    } else {
      results = await db.query(
        'users',
        columns: ['id'],
        where: 'phone = ?',
        whereArgs: [normalized],
        limit: 1,
      );
    }
    return results.isNotEmpty;
  }

  @override
  Future<List<Stay>> getStaysForUser(int userId) async {
    final db = await _db;
    final results = await db.query(
      'stays',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'start_date DESC',
    );
    return results.map((map) => Stay.fromMap(map)).toList();
  }

  @override
  Future<Stay> addStay(Stay stay) async {
    final db = await _db;
    final id = await db.insert('stays', stay.toMap());
    return stay.copyWith(id: id);
  }

  @override
  Future<int> deleteStay(int stayId) async {
    final db = await _db;
    return await db.delete(
      'stays',
      where: 'id = ?',
      whereArgs: [stayId],
    );
  }

  @override
  Future<int> getStaysCountForUser(int userId) async {
    final db = await _db;
    final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM stays WHERE user_id = ?',
      [userId],
    ));
    return count ?? 0;
  }

  @override
  Future<List<User>> getAllUsers({String? query, String? role}) async {
    final db = await _db;
    final whereClauses = <String>["role != 'admin'"];
    final whereArgs = <dynamic>[];

    if (role != null && role.isNotEmpty && role != 'all') {
      whereClauses.add('role = ?');
      whereArgs.add(role.toLowerCase());
    }

    if (query != null && query.trim().isNotEmpty) {
      final sanitized = '%${query.trim().toLowerCase()}%';
      whereClauses.add('(LOWER(full_name) LIKE ? OR LOWER(email) LIKE ?)');
      whereArgs.add(sanitized);
      whereArgs.add(sanitized);
    }

    final results = await db.query(
      'users',
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'full_name COLLATE NOCASE ASC',
    );

    return results.map((map) => User.fromMap(map)).toList();
  }

  @override
  Future<Map<String, int>> countByRole() async {
    final db = await _db;
    final results = await db.rawQuery(
      "SELECT role, COUNT(*) as cnt FROM users WHERE role != 'admin' GROUP BY role",
    );
    final counts = <String, int>{
      'camper': 0,
      'organizer': 0,
    };
    for (final row in results) {
      final r = row['role'] as String?;
      final c = row['cnt'] as int? ?? 0;
      if (r != null && counts.containsKey(r)) {
        counts[r] = c;
      }
    }
    return counts;
  }

  @override
  Future<User> createUserByAdmin(User user) async {
    if (user.role == 'admin') {
      throw const SecurityException(
          'Cannot create admin account from administration screen.');
    }
    return await createUser(user);
  }

  @override
  Future<int> updateUserByAdmin(User user) async {
    if (user.id == null) {
      throw ArgumentError('Cannot update user without a primary ID.');
    }
    final existing = await getUserById(user.id!);
    if (existing != null && existing.isAdmin) {
      throw const SecurityException(
          'Cannot update an administrator account.');
    }
    if (user.role == 'admin') {
      throw const SecurityException(
          'Cannot promote an account to administrator.');
    }
    return await updateUser(user);
  }

  @override
  Future<int> deleteUserByAdmin(int id) async {
    final target = await getUserById(id);
    if (target == null) return 0;
    if (target.isAdmin) {
      throw const SecurityException(
          'Cannot delete an administrator account.');
    }
    return await deleteUser(id);
  }

  @override
  Future<int> getStayCount(int userId) async {
    return await getStaysCountForUser(userId);
  }

  @override
  Future<OrganizerApplication> createOrganizerApplication(
    OrganizerApplication application,
  ) async {
    final db = await _db;
    final id = await db.insert('organizer_applications', application.toMap());
    return application.copyWith(id: id);
  }

  @override
  Future<OrganizerApplication?> getLatestOrganizerApplicationForUser(
    int userId,
  ) async {
    final db = await _db;
    final results = await db.query(
      'organizer_applications',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (results.isEmpty) return null;
    return OrganizerApplication.fromMap(results.first);
  }

  @override
  Future<List<OrganizerApplication>> getPendingOrganizerApplications() async {
    final db = await _db;
    final results = await db.query(
      'organizer_applications',
      where: 'status = ?',
      whereArgs: [OrganizerApplicationStatus.pending],
      orderBy: 'created_at DESC',
    );
    return results.map((m) => OrganizerApplication.fromMap(m)).toList();
  }

  @override
  Future<void> approveOrganizerApplication(int applicationId) async {
    final db = await _db;
    final nowIso = DateFormatFr.toIso(DateTime.now());
    await db.transaction((txn) async {
      final rows = await txn.query(
        'organizer_applications',
        where: 'id = ?',
        whereArgs: [applicationId],
        limit: 1,
      );
      if (rows.isEmpty) return;
      final app = OrganizerApplication.fromMap(rows.first);

      await txn.update(
        'organizer_applications',
        {
          'status': OrganizerApplicationStatus.approved,
          'reviewed_at': nowIso,
        },
        where: 'id = ?',
        whereArgs: [applicationId],
      );

      await txn.update(
        'users',
        {
          'role': 'organizer',
          'updated_at': nowIso,
        },
        where: 'id = ? AND role != ?',
        whereArgs: [app.userId, 'admin'],
      );
    });
  }

  @override
  Future<void> rejectOrganizerApplication(
    int applicationId, {
    String? reason,
  }) async {
    final db = await _db;
    final nowIso = DateFormatFr.toIso(DateTime.now());
    await db.update(
      'organizer_applications',
      {
        'status': OrganizerApplicationStatus.rejected,
        'admin_note':
            (reason != null && reason.trim().isNotEmpty) ? reason.trim() : null,
        'reviewed_at': nowIso,
      },
      where: 'id = ?',
      whereArgs: [applicationId],
    );
  }
}
