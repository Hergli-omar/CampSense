import 'package:sqflite/sqflite.dart';
import '../../../core/database/module_schema.dart';

/// Schéma de base de données pour le module User.
///
/// Gère la création et les migrations des tables:
/// - `users`: comptes des campeurs, organisateurs et administrateur.
/// - `stays`: historique provisoire des séjours (en attendant le module Event).
///
/// NOTE:
/// Les tables des autres modules qui font référence à un utilisateur
/// doivent pointer vers `users(id)` avec la contrainte adaptée (ex: ON DELETE CASCADE).
class UserSchema implements ModuleSchema {
  @override
  String get moduleName => 'user';

  @override
  Future<void> onCreate(Database db) async {
    // 1. Table users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL,
        experience_level TEXT NOT NULL DEFAULT 'beginner',
        phone TEXT,
        birth_date TEXT,
        country TEXT,
        governorate_id TEXT,
        region TEXT,
        city TEXT,
        profile_photo_path TEXT,
        cover_photo_path TEXT,
        emergency_contact_name TEXT,
        emergency_contact_phone TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    ''');

    // 2. Table stays (historique séjours provisoire)
    await db.execute('''
      CREATE TABLE stays (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        place_name TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        notes TEXT
      );
    ''');

    // 3. Table organizer_applications (demandes de passage au rôle Organisateur)
    await _createOrganizerApplicationsTable(db);
  }

  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _addColumnIfMissing(db, 'users', 'phone', 'TEXT');
      await _addColumnIfMissing(db, 'users', 'birth_date', 'TEXT');
      await _addColumnIfMissing(db, 'users', 'country', 'TEXT');
      await _addColumnIfMissing(db, 'users', 'city', 'TEXT');
      await _addColumnIfMissing(db, 'users', 'profile_photo_path', 'TEXT');
    }
    if (oldVersion < 3) {
      await _addColumnIfMissing(db, 'users', 'governorate_id', 'TEXT');
      await _addColumnIfMissing(db, 'users', 'region', 'TEXT');
    }
    if (oldVersion < 4) {
      await _createOrganizerApplicationsTable(db);
    }
    if (oldVersion < 5) {
      await _addColumnIfMissing(db, 'users', 'cover_photo_path', 'TEXT');
    }
  }

  Future<void> _createOrganizerApplicationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS organizer_applications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        organizer_type TEXT NOT NULL,
        organization_name TEXT,
        years_experience INTEGER NOT NULL,
        presentation TEXT NOT NULL,
        proof_path TEXT NOT NULL,
        accepted_safety_charter INTEGER NOT NULL,
        social_link TEXT,
        status TEXT NOT NULL,
        admin_note TEXT,
        created_at TEXT NOT NULL,
        reviewed_at TEXT
      );
    ''');
  }

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String type,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((col) => col['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $type');
    }
  }
}
