import '../data/transport_repository.dart';
import '../models/place.dart';
import '../models/trip.dart';

/// Ajoute quelques trajets de démonstration si la table est vide.
class TransportSeeder {
  TransportSeeder._();

  static Future<void> seedIfEmpty(
    TransportRepository repo, {
    required int driverId,
    required String driverName,
  }) async {
    final existing = await repo.getTrips();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final iso = now.toIso8601String();

    Trip make(String type, String from, String to, int days, int hour,
        int seats, double price, String meeting, String? notes,
        [String? outing]) {
      final a = TransportPlaces.byName(from)!;
      final b = TransportPlaces.byName(to)!;
      return Trip(
        userId: driverId,
        ownerName: driverName,
        type: type,
        fromName: a.name,
        fromLat: a.lat,
        fromLng: a.lng,
        toName: b.name,
        toLat: b.lat,
        toLng: b.lng,
        meetingPoint: meeting,
        departureAt: DateTime(now.year, now.month, now.day + days, hour)
            .toIso8601String(),
        seats: seats,
        price: price,
        notes: notes,
        outingName: outing,
        createdAt: iso,
        updatedAt: iso,
      );
    }

    final trips = [
      make(TripType.offer, 'Tunis', 'Aïn Draham', 2, 8, 3, 25,
          'Station Agil, Les Berges du Lac', 'Place pour les sacs et les tentes.',
          'Bivouac de Aïn Draham'),
      make(TripType.offer, 'Sousse', 'Tozeur', 5, 6, 2, 45,
          'Gare de Sousse', 'Départ tôt pour le coucher de soleil dans les dunes.'),
      make(TripType.request, 'Ariana', 'El Haouaria', 3, 9, 2, 15,
          'Centre-ville d’Ariana', 'Deux campeurs avec sacs à dos.'),
    ];
    for (final t in trips) {
      await repo.createTrip(t);
    }
  }
}
