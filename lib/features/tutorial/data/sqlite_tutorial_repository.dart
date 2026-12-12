import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../models/guide.dart';
import '../models/guide_step.dart';
import 'tutorial_repository.dart';

/// SQLite implementation of [TutorialRepository].
///
/// Isolated database layer: to migrate to Firebase or a REST API,
/// implement [TutorialRepository] and swap the dependency injection.
class SqliteTutorialRepository implements TutorialRepository {
  final AppDatabase _dbManager;

  SqliteTutorialRepository([AppDatabase? dbManager])
      : _dbManager = dbManager ?? AppDatabase.instance;

  Future<Database> get _db async => await _dbManager.database;

  @override
  Future<List<Guide>> getGuides({
    String? query,
    String? category,
    int? userId,
  }) async {
    final db = await _db;
    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (query != null && query.trim().isNotEmpty) {
      final sanitized = '%${query.trim()}%';
      whereClauses.add('title LIKE ?');
      whereArgs.add(sanitized);
    }

    if (category != null && category.isNotEmpty) {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    if (userId != null) {
      whereClauses.add('user_id = ?');
      whereArgs.add(userId);
    }

    final results = await db.query(
      'guides_tutoriels',
      columns: [
        'id',
        'user_id',
        'author_name',
        'title',
        'category',
        'difficulty',
        'duration_minutes',
        'linked_tool',
        'created_at',
        'updated_at',
        '(SELECT COUNT(*) FROM guides_etapes '
        'WHERE guides_etapes.guide_id = guides_tutoriels.id) AS step_count',
      ],
      where: whereClauses.isNotEmpty ? whereClauses.join(' AND ') : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'created_at DESC',
    );

    return results.map((map) => Guide.fromMap(map)).toList();
  }

  @override
  Future<Guide?> getGuideById(int id) async {
    final db = await _db;
    final results = await db.query(
      'guides_tutoriels',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;

    final guide = Guide.fromMap(results.first);

    final steps = await db.query(
      'guides_etapes',
      where: 'guide_id = ?',
      whereArgs: [guide.id],
      orderBy: 'position ASC',
    );

    return guide.copyWith(
      steps: steps.map((map) => GuideStep.fromMap(map)).toList(),
    );
  }

  @override
  Future<Guide> createGuide(Guide guide) async {
    final db = await _db;
    return await db.transaction((txn) async {
      final guideId = await txn.insert(
        'guides_tutoriels',
        guide.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      final createdGuide = guide.copyWith(id: guideId);

      for (final step in guide.steps) {
        await txn.insert(
          'guides_etapes',
          step.copyWith(guideId: guideId).toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }

      return createdGuide.copyWith(
        steps: guide.steps.map((step) => step.copyWith(guideId: guideId)).toList(),
      );
    });
  }

  @override
  Future<int> updateGuide(Guide guide) async {
    final db = await _db;
    return await db.transaction((txn) async {
      if (guide.id == null) {
        throw ArgumentError('Cannot update guide without a primary ID.');
      }

      final affected = await txn.update(
        'guides_tutoriels',
        guide.toMap(),
        where: 'id = ?',
        whereArgs: [guide.id],
      );

      await txn.delete(
        'guides_etapes',
        where: 'guide_id = ?',
        whereArgs: [guide.id],
      );

      for (final step in guide.steps) {
        await txn.insert(
          'guides_etapes',
          step.copyWith(guideId: guide.id).toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }

      return affected;
    });
  }

  @override
  Future<int> deleteGuide(int id) async {
    final db = await _db;
    // Foreign key ON DELETE CASCADE automatically removes steps in 'guides_etapes'.
    return await db.delete(
      'guides_tutoriels',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
