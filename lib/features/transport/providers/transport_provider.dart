import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/transport_repository.dart';
import '../models/reservation.dart';
import '../models/trip.dart';
import '../services/gps_service.dart';
import '../transport_strings.dart';

/// État du module Transport : recherche de trajets, position GPS de
/// l'utilisateur et suivi en direct du conducteur.
class TransportProvider extends ChangeNotifier {
  final TransportRepository _repo;
  final GpsService _gps;

  TransportProvider(this._repo, {GpsService gps = const GeolocatorGpsService()})
      : _gps = gps;

  List<Trip> _all = [];
  Set<int> _bookedTripIds = {};
  bool _isLoading = false;
  String? _error;
  int? _userId;

  // Critères de recherche (écran « La route se partage »)
  String _fromQuery = '';
  String _toQuery = '';
  DateTime? _date;

  GeoPoint? _myPosition;
  bool _isLocating = false;
  String? _lastFixAt;

  StreamSubscription<GeoPoint>? _trackingSub;
  int? _trackingTripId;

  // ---------------------------------------------------------------- getters

  String get fromQuery => _fromQuery;
  String get toQuery => _toQuery;
  DateTime? get date => _date;
  bool get isLoading => _isLoading;
  String? get errorMessage => _error;
  GeoPoint? get myPosition => _myPosition;
  bool get isLocating => _isLocating;
  String? get lastFixAt => _lastFixAt;
  int? get trackingTripId => _trackingTripId;
  bool isBooked(Trip t) => t.id != null && _bookedTripIds.contains(t.id);

  /// Trajets à venir correspondant à la recherche.
  List<Trip> get trips {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool matches(String value, String q) =>
        q.trim().isEmpty || _norm(value).contains(_norm(q));
    return _all.where((t) {
      final d = t.departure;
      if (d.isBefore(today)) return false;
      if (!matches('${t.fromName} ${t.meetingPoint}', _fromQuery)) return false;
      if (!matches('${t.toName} ${t.outingName ?? ''}', _toQuery)) return false;
      if (_date != null &&
          (d.year != _date!.year || d.month != _date!.month || d.day != _date!.day)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  bool get hasSearch =>
      _fromQuery.trim().isNotEmpty || _toQuery.trim().isNotEmpty || _date != null;

  static String _norm(String s) {
    const from = 'àâäáéèêëîïíôöóùûüúçÀÂÄÁÉÈÊËÎÏÍÔÖÓÙÛÜÚÇ';
    const to = 'aaaaeeeeiiiooouuuucAAAAEEEEIIIOOOUUUUC';
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString().toLowerCase();
  }

  // ---------------------------------------------------------------- READ

  Future<void> load({required int? userId}) async {
    _userId = userId;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _repo.getTrips();
      if (userId != null) {
        final booked = await _repo.getTrips(passengerId: userId);
        _bookedTripIds = booked.map((t) => t.id!).toSet();
      } else {
        _bookedTripIds = {};
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Applique les critères du formulaire de recherche.
  void search({String? from, String? to, DateTime? date, bool clearDate = false}) {
    if (from != null) _fromQuery = from;
    if (to != null) _toQuery = to;
    if (clearDate) {
      _date = null;
    } else if (date != null) {
      _date = date;
    }
    notifyListeners();
  }

  void clearSearch() {
    _fromQuery = '';
    _toQuery = '';
    _date = null;
    notifyListeners();
  }

  Future<Trip?> getTrip(int id) => _repo.getTripById(id);
  Future<List<Reservation>> getReservations(int tripId) =>
      _repo.getReservations(tripId);

  // ---------------------------------------------------------------- GPS

  Future<GeoPoint?> locateMe() async {
    _isLocating = true;
    notifyListeners();
    try {
      final p = await _gps.currentPosition();
      if (p != null) {
        _myPosition = p;
        _lastFixAt = DateTime.now().toIso8601String();
      }
    } catch (_) {
      // GPS indisponible (émulateur, permissions, tests)
    } finally {
      _isLocating = false;
      notifyListeners();
    }
    return _myPosition;
  }

  /// Démarre le partage de la position du conducteur pour [trip].
  Future<void> startTracking(Trip trip) async {
    if (trip.id == null) return;
    await stopTracking();
    _trackingTripId = trip.id;
    notifyListeners();
    _trackingSub = _gps.positionStream().listen(
      (p) async {
        final at = DateTime.now().toIso8601String();
        _myPosition = p;
        _lastFixAt = at;
        await _repo.updateDriverPosition(trip.id!, p.lat, p.lng, at);
        notifyListeners();
      },
      onError: (_) => stopTracking(),
    );
  }

  Future<void> stopTracking() async {
    await _trackingSub?.cancel();
    _trackingSub = null;
    _trackingTripId = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------- CREATE / UPDATE / DELETE

  Future<bool> saveTrip(Trip trip, {required int? currentUserId}) async {
    if (currentUserId == null) {
      _error = TransportStrings.errorNotLoggedIn;
      notifyListeners();
      return false;
    }
    try {
      if (trip.id == null) {
        await _repo.createTrip(trip);
      } else {
        final existing = await _repo.getTripById(trip.id!);
        if (existing == null) {
          _error = TransportStrings.tripNotFound;
          return false;
        }
        if (!existing.isOwnedBy(currentUserId)) {
          _error = TransportStrings.errorNotOwner;
          return false;
        }
        await _repo.updateTrip(
          trip.copyWith(updatedAt: DateTime.now().toIso8601String()),
        );
      }
      await load(userId: currentUserId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTrip(Trip trip, {required int? currentUserId}) async {
    if (!trip.isOwnedBy(currentUserId)) {
      _error = TransportStrings.errorNotOwner;
      return false;
    }
    if (_trackingTripId == trip.id) await stopTracking();
    await _repo.deleteTrip(trip.id!);
    await load(userId: currentUserId);
    return true;
  }

  // ---------------------------------------------------------------- RÉSERVATIONS

  Future<bool> reserve(
    Trip trip, {
    required int? currentUserId,
    required String passengerName,
    required int seats,
  }) async {
    if (currentUserId == null) {
      _error = TransportStrings.errorNotLoggedIn;
      return false;
    }
    if (trip.isOffer && seats > trip.seatsLeft) {
      _error = TransportStrings.errorNotEnoughSeats;
      return false;
    }
    await _repo.reserve(Reservation(
      tripId: trip.id!,
      userId: currentUserId,
      passengerName: passengerName,
      seats: seats,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await load(userId: currentUserId);
    return true;
  }

  Future<void> cancelReservation(Trip trip, {required int? currentUserId}) async {
    if (currentUserId == null || trip.id == null) return;
    await _repo.cancelReservation(trip.id!, currentUserId);
    await load(userId: currentUserId);
  }

  /// Recharge avec le dernier utilisateur connu.
  Future<void> refresh() => load(userId: _userId);

  @override
  void dispose() {
    _trackingSub?.cancel();
    super.dispose();
  }
}
