/// Réservation d'un passager sur un trajet (table `trips_reservations`).
class Reservation {
  final int? id;
  final int tripId;
  final int userId;
  final String passengerName;
  final int seats;
  final String createdAt;

  const Reservation({
    this.id,
    required this.tripId,
    required this.userId,
    required this.passengerName,
    required this.seats,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'trip_id': tripId,
        'user_id': userId,
        'passenger_name': passengerName,
        'seats': seats,
        'created_at': createdAt,
      };

  factory Reservation.fromMap(Map<String, dynamic> m) => Reservation(
        id: m['id'] as int?,
        tripId: m['trip_id'] as int,
        userId: m['user_id'] as int,
        passengerName: m['passenger_name'] as String,
        seats: m['seats'] as int,
        createdAt: m['created_at'] as String,
      );
}
