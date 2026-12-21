import 'package:campsense/features/transport/models/trip.dart';
import 'package:campsense/features/transport/providers/transport_provider.dart';
import 'package:campsense/features/transport/services/geo_utils.dart';
import 'package:campsense/features/transport/services/gps_service.dart';
import 'package:campsense/features/transport/services/trip_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'transport_test_doubles.dart';

Trip _trip({int userId = 1, String type = TripType.offer, int seats = 3}) {
  final now = DateTime.now().toIso8601String();
  return Trip(
    userId: userId,
    ownerName: 'Noé Bernard',
    type: type,
    fromName: 'Tunis',
    fromLat: 36.8065,
    fromLng: 10.1815,
    toName: 'Aïn Draham',
    toLat: 36.7797,
    toLng: 8.6878,
    meetingPoint: 'Station Agil',
    departureAt: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
    seats: seats,
    price: 25,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('GeoUtils (GPS)', () {
    test('distance Tunis → Aïn Draham ≈ 134 km à vol d’oiseau', () {
      final d = GeoUtils.distanceKm(36.8065, 10.1815, 36.7797, 8.6878);
      expect(d, closeTo(134, 3));
    });

    test('distance nulle pour un même point', () {
      expect(GeoUtils.distanceKm(36.8, 10.1, 36.8, 10.1), 0);
    });

    test('lieu le plus proche', () {
      expect(GeoUtils.nearestPlace(36.80, 10.18).name, 'Tunis');
    });

    test('formats', () {
      expect(GeoUtils.formatKm(0.42), '420 m');
      expect(GeoUtils.formatKm(3.26), '3,3 km');
      expect(GeoUtils.formatDuration(const Duration(minutes: 95)), '1 h 35');
      expect(GeoUtils.formatPrice(0), 'Gratuit');
      expect(GeoUtils.formatPrice(25), '25 DT');
    });
  });

  group('TransportProvider (CRUD)', () {
    late InMemoryTransportRepository repo;
    late FakeGpsService gps;
    late TransportProvider provider;

    setUp(() {
      repo = InMemoryTransportRepository();
      gps = FakeGpsService(const GeoPoint(36.8, 10.18));
      provider = TransportProvider(repo, gps: gps);
    });

    test('Create + Read', () async {
      expect(await provider.saveTrip(_trip(), currentUserId: 1), isTrue);
      expect(provider.trips, hasLength(1));
    });

    test('Create refusé sans utilisateur connecté', () async {
      expect(await provider.saveTrip(_trip(), currentUserId: null), isFalse);
    });

    test('Update par le propriétaire uniquement', () async {
      await provider.saveTrip(_trip(), currentUserId: 1);
      final t = provider.trips.first;
      expect(await provider.saveTrip(t.copyWith(seats: 4), currentUserId: 2), isFalse);
      expect(await provider.saveTrip(t.copyWith(seats: 4), currentUserId: 1), isTrue);
      expect(provider.trips.first.seats, 4);
    });

    test('Delete par le propriétaire uniquement', () async {
      await provider.saveTrip(_trip(), currentUserId: 1);
      final t = provider.trips.first;
      expect(await provider.deleteTrip(t, currentUserId: 2), isFalse);
      expect(await provider.deleteTrip(t, currentUserId: 1), isTrue);
      expect(provider.trips, isEmpty);
    });

    test('Réservation puis annulation', () async {
      await provider.saveTrip(_trip(seats: 3), currentUserId: 1);
      var t = provider.trips.first;
      expect(
        await provider.reserve(t, currentUserId: 2, passengerName: 'Azza', seats: 2),
        isTrue,
      );
      t = provider.trips.first;
      expect(t.seatsLeft, 1);
      expect(provider.isBooked(t), isTrue);
      expect(
        await provider.reserve(t, currentUserId: 3, passengerName: 'Sami', seats: 2),
        isFalse,
      );
      await provider.cancelReservation(t, currentUserId: 2);
      expect(provider.trips.first.seatsLeft, 3);
    });

    test('Recherche par départ, destination et date', () async {
      await provider.saveTrip(_trip(), currentUserId: 1);
      final other = _trip(userId: 2).copyWith(
        fromName: 'Sousse',
        toName: 'Tozeur',
        departureAt: DateTime.now().add(const Duration(days: 5)).toIso8601String(),
      );
      await provider.saveTrip(other, currentUserId: 2);
      expect(provider.trips, hasLength(2));

      provider.search(from: 'tunis');
      expect(provider.trips.single.fromName, 'Tunis');

      provider.search(from: '', to: 'ain draham'); // sans accent
      expect(provider.trips.single.toName, 'Aïn Draham');

      provider.clearSearch();
      provider.search(date: DateTime.now().add(const Duration(days: 5)));
      expect(provider.trips.single.toName, 'Tozeur');
    });

    test('Format maquette « 07 h 45 · 1 place libre · 54 km »', () {
      final s = TripFormat.summary(
        departure: DateTime(2027, 6, 18, 7, 45),
        seatsLeft: 1,
        seats: 3,
        isOffer: true,
        km: 54,
      );
      expect(s, '07 h 45 · 1 place libre · 54 km');
      expect(TripFormat.names(['Camille', 'Léa']), 'Camille et Léa');
    });

    test('Position GPS et suivi du conducteur', () async {
      expect(await provider.locateMe(), isNotNull);
      await provider.saveTrip(_trip(), currentUserId: 1);
      final t = provider.trips.first;
      await provider.startTracking(t);
      gps.controller.add(const GeoPoint(36.7, 9.5));
      await Future<void>.delayed(Duration.zero);
      final updated = await repo.getTripById(t.id!);
      expect(updated!.driverLat, 36.7);
      await provider.stopTracking();
      expect(provider.trackingTripId, isNull);
    });
  });
}
