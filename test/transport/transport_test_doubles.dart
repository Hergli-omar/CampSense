import 'dart:async';

import 'package:campsense/features/transport/data/transport_repository.dart';
import 'package:campsense/features/transport/models/reservation.dart';
import 'package:campsense/features/transport/models/trip.dart';
import 'package:campsense/features/transport/services/gps_service.dart';

/// Dépôt en mémoire pour des tests rapides et déterministes.
class InMemoryTransportRepository implements TransportRepository {
  final List<Trip> _trips = [];
  final List<Reservation> _res = [];
  int _nextTrip = 1;
  int _nextRes = 1;

  Trip _withSeats(Trip t) => t.copyWith(
        reservedSeats: _res
            .where((r) => r.tripId == t.id)
            .fold<int>(0, (s, r) => s + r.seats),
      );

  @override
  Future<List<Trip>> getTrips({String? type, int? ownerId, int? passengerId}) async {
    final list = _trips.where((t) {
      if (type != null && t.type != type) return false;
      if (ownerId != null && t.userId != ownerId) return false;
      if (passengerId != null &&
          !_res.any((r) => r.tripId == t.id && r.userId == passengerId)) {
        return false;
      }
      return true;
    }).map(_withSeats).toList()
      ..sort((a, b) => a.departureAt.compareTo(b.departureAt));
    return list;
  }

  @override
  Future<Trip?> getTripById(int id) async {
    for (final t in _trips) {
      if (t.id == id) return _withSeats(t);
    }
    return null;
  }

  @override
  Future<Trip> createTrip(Trip trip) async {
    final t = trip.copyWith(id: _nextTrip++);
    _trips.add(t);
    return t;
  }

  @override
  Future<int> updateTrip(Trip trip) async {
    final i = _trips.indexWhere((t) => t.id == trip.id);
    if (i < 0) return 0;
    _trips[i] = trip;
    return 1;
  }

  @override
  Future<int> deleteTrip(int id) async {
    _res.removeWhere((r) => r.tripId == id);
    final before = _trips.length;
    _trips.removeWhere((t) => t.id == id);
    return before - _trips.length;
  }

  @override
  Future<void> updateDriverPosition(int tripId, double lat, double lng, String at) async {
    final i = _trips.indexWhere((t) => t.id == tripId);
    if (i >= 0) {
      _trips[i] = _trips[i].copyWith(driverLat: lat, driverLng: lng, driverUpdatedAt: at);
    }
  }

  @override
  Future<List<Reservation>> getReservations(int tripId) async =>
      _res.where((r) => r.tripId == tripId).toList();

  @override
  Future<Reservation> reserve(Reservation reservation) async {
    _res.removeWhere(
      (r) => r.tripId == reservation.tripId && r.userId == reservation.userId,
    );
    final r = Reservation(
      id: _nextRes++,
      tripId: reservation.tripId,
      userId: reservation.userId,
      passengerName: reservation.passengerName,
      seats: reservation.seats,
      createdAt: reservation.createdAt,
    );
    _res.add(r);
    return r;
  }

  @override
  Future<int> cancelReservation(int tripId, int userId) async {
    final before = _res.length;
    _res.removeWhere((r) => r.tripId == tripId && r.userId == userId);
    return before - _res.length;
  }
}

/// GPS simulé : position fixe et flux contrôlable.
class FakeGpsService implements GpsService {
  GeoPoint? position;
  final StreamController<GeoPoint> controller = StreamController.broadcast();

  FakeGpsService([this.position]);

  @override
  Future<GeoPoint?> currentPosition() async => position;

  @override
  Stream<GeoPoint> positionStream() => controller.stream;
}
