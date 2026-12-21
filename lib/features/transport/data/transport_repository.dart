import '../models/reservation.dart';
import '../models/trip.dart';

/// Contrat CRUD du module Transport. Les écrans et providers ne passent que
/// par cette interface (jamais par sqflite directement).
abstract class TransportRepository {
  /// Trajets à venir, triés par date de départ.
  /// [type] filtre offres / demandes, [ownerId] les trajets d'un utilisateur,
  /// [passengerId] ceux où il a réservé.
  Future<List<Trip>> getTrips({String? type, int? ownerId, int? passengerId});

  Future<Trip?> getTripById(int id);
  Future<Trip> createTrip(Trip trip);
  Future<int> updateTrip(Trip trip);
  Future<int> deleteTrip(int id);

  /// Met à jour la position GPS en direct du conducteur.
  Future<void> updateDriverPosition(int tripId, double lat, double lng, String at);

  Future<List<Reservation>> getReservations(int tripId);
  Future<Reservation> reserve(Reservation reservation);
  Future<int> cancelReservation(int tripId, int userId);
}
