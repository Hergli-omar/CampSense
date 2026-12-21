import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../models/reservation.dart';
import '../models/trip.dart';
import 'transport_repository.dart';

/// Implémentation SQLite de [TransportRepository].
class SqliteTransportRepository implements TransportRepository {
  final AppDatabase _dbManager;

  SqliteTransportRepository([AppDatabase? dbManager])
      : _dbManager = dbManager ?? AppDatabase.instance;

  Future<Database> get _db => _dbManager.database;

  static const String _reservedCol =
      '(SELECT COALESCE(SUM(r.seats), 0) FROM trips_reservations r '
      'WHERE r.trip_id = t.id) AS reserved_seats';

  @override
  Future<List<Trip>> getTrips({
    String? type,
    int? ownerId,
    int? passengerId,
  }) async {
    final db = await _db;
    final where = <String>[];
    final args = <Object?>[];

    if (type != null) {
      where.add('t.type = ?');
      args.add(type);
    }
    if (ownerId != null) {
      where.add('t.user_id = ?');
      args.add(ownerId);
    }
    if (passengerId != null) {
      where.add(
        't.id IN (SELECT trip_id FROM trips_reservations WHERE user_id = ?)',
      );
      args.add(passengerId);
    }

    final rows = await db.rawQuery(
      'SELECT t.*, $_reservedCol FROM trips_trajets t '
      '${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
      'ORDER BY t.departure_at ASC',
      args,
    );
    return rows.map(Trip.fromMap).toList();
  }

  @override
  Future<Trip?> getTripById(int id) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT t.*, $_reservedCol FROM trips_trajets t WHERE t.id = ? LIMIT 1',
      [id],
    );
    return rows.isEmpty ? null : Trip.fromMap(rows.first);
  }

  @override
  Future<Trip> createTrip(Trip trip) async {
    final db = await _db;
    final id = await db.insert('trips_trajets', trip.toMap());
    return trip.copyWith(id: id);
  }

  @override
  Future<int> updateTrip(Trip trip) async {
    final db = await _db;
    return db.update(
      'trips_trajets',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
  }

  @override
  Future<int> deleteTrip(int id) async {
    final db = await _db;
    // Les réservations sont supprimées par ON DELETE CASCADE.
    return db.delete('trips_trajets', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> updateDriverPosition(
    int tripId,
    double lat,
    double lng,
    String at,
  ) async {
    final db = await _db;
    await db.update(
      'trips_trajets',
      {'driver_lat': lat, 'driver_lng': lng, 'driver_updated_at': at},
      where: 'id = ?',
      whereArgs: [tripId],
    );
  }

  @override
  Future<List<Reservation>> getReservations(int tripId) async {
    final db = await _db;
    final rows = await db.query(
      'trips_reservations',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'created_at ASC',
    );
    return rows.map(Reservation.fromMap).toList();
  }

  @override
  Future<Reservation> reserve(Reservation reservation) async {
    final db = await _db;
    final id = await db.insert(
      'trips_reservations',
      reservation.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return Reservation(
      id: id,
      tripId: reservation.tripId,
      userId: reservation.userId,
      passengerName: reservation.passengerName,
      seats: reservation.seats,
      createdAt: reservation.createdAt,
    );
  }

  @override
  Future<int> cancelReservation(int tripId, int userId) async {
    final db = await _db;
    return db.delete(
      'trips_reservations',
      where: 'trip_id = ? AND user_id = ?',
      whereArgs: [tripId, userId],
    );
  }
}
