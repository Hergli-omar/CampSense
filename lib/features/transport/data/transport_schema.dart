import 'package:sqflite/sqflite.dart';
import '../../../core/database/module_schema.dart';

/// Schéma SQLite du module Transport.
///
/// - `trips_trajets` : trajets (offres / demandes). Appartient au conducteur
///   ou demandeur → ON DELETE CASCADE sur `users`.
/// - `trips_reservations` : places réservées. Supprimer un compte retire
///   seulement ses réservations, pas le trajet parent.
class TransportSchema implements ModuleSchema {
  @override
  String get moduleName => 'transport';

  @override
  Future<void> onCreate(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS trips_trajets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        owner_name TEXT NOT NULL,
        type TEXT NOT NULL,
        from_name TEXT NOT NULL,
        from_lat REAL NOT NULL,
        from_lng REAL NOT NULL,
        to_name TEXT NOT NULL,
        to_lat REAL NOT NULL,
        to_lng REAL NOT NULL,
        meeting_point TEXT NOT NULL,
        departure_at TEXT NOT NULL,
        seats INTEGER NOT NULL,
        price REAL NOT NULL DEFAULT 0,
        notes TEXT,
        outing_name TEXT,
        driver_lat REAL,
        driver_lng REAL,
        driver_updated_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS trips_reservations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        trip_id INTEGER NOT NULL REFERENCES trips_trajets(id) ON DELETE CASCADE,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        passenger_name TEXT NOT NULL,
        seats INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        UNIQUE(trip_id, user_id)
      );
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_trips_reservations_trip ON trips_reservations(trip_id);',
    );
  }

  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Création idempotente : les installations existantes récupèrent les tables.
    await onCreate(db);
  }
}
