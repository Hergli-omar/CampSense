/// Type de trajet : une offre de conducteur ou une demande de passager.
class TripType {
  TripType._();
  static const String offer = 'offer';
  static const String request = 'request';
}

/// Trajet de covoiturage vers un lieu de camping (table `trips_trajets`).
class Trip {
  final int? id;
  final int userId;
  final String ownerName;
  final String type;
  final String fromName;
  final double fromLat;
  final double fromLng;
  final String toName;
  final double toLat;
  final double toLng;
  final String meetingPoint;
  final String departureAt;
  final int seats;
  final double price;
  final String? notes;
  final String? outingName;
  final double? driverLat;
  final double? driverLng;
  final String? driverUpdatedAt;
  final String createdAt;
  final String updatedAt;

  /// Nombre de places déjà réservées (calculé, non stocké).
  final int reservedSeats;

  const Trip({
    this.id,
    required this.userId,
    required this.ownerName,
    required this.type,
    required this.fromName,
    required this.fromLat,
    required this.fromLng,
    required this.toName,
    required this.toLat,
    required this.toLng,
    required this.meetingPoint,
    required this.departureAt,
    required this.seats,
    required this.price,
    this.notes,
    this.outingName,
    this.driverLat,
    this.driverLng,
    this.driverUpdatedAt,
    required this.createdAt,
    required this.updatedAt,
    this.reservedSeats = 0,
  });

  bool get isOffer => type == TripType.offer;
  int get seatsLeft => (seats - reservedSeats).clamp(0, seats);
  bool get isFull => isOffer && seatsLeft == 0;
  bool get hasDriverPosition => driverLat != null && driverLng != null;
  DateTime get departure => DateTime.tryParse(departureAt) ?? DateTime.now();
  bool isOwnedBy(int? uid) => uid != null && uid == userId;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'user_id': userId,
        'owner_name': ownerName,
        'type': type,
        'from_name': fromName,
        'from_lat': fromLat,
        'from_lng': fromLng,
        'to_name': toName,
        'to_lat': toLat,
        'to_lng': toLng,
        'meeting_point': meetingPoint,
        'departure_at': departureAt,
        'seats': seats,
        'price': price,
        'notes': notes,
        'outing_name': outingName,
        'driver_lat': driverLat,
        'driver_lng': driverLng,
        'driver_updated_at': driverUpdatedAt,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory Trip.fromMap(Map<String, dynamic> m) => Trip(
        id: m['id'] as int?,
        userId: m['user_id'] as int,
        ownerName: m['owner_name'] as String,
        type: m['type'] as String,
        fromName: m['from_name'] as String,
        fromLat: (m['from_lat'] as num).toDouble(),
        fromLng: (m['from_lng'] as num).toDouble(),
        toName: m['to_name'] as String,
        toLat: (m['to_lat'] as num).toDouble(),
        toLng: (m['to_lng'] as num).toDouble(),
        meetingPoint: m['meeting_point'] as String,
        departureAt: m['departure_at'] as String,
        seats: m['seats'] as int,
        price: (m['price'] as num).toDouble(),
        notes: m['notes'] as String?,
        outingName: m['outing_name'] as String?,
        driverLat: (m['driver_lat'] as num?)?.toDouble(),
        driverLng: (m['driver_lng'] as num?)?.toDouble(),
        driverUpdatedAt: m['driver_updated_at'] as String?,
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
        reservedSeats: (m['reserved_seats'] as int?) ?? 0,
      );

  Trip copyWith({
    int? id,
    String? type,
    String? fromName,
    double? fromLat,
    double? fromLng,
    String? toName,
    double? toLat,
    double? toLng,
    String? meetingPoint,
    String? departureAt,
    int? seats,
    double? price,
    String? notes,
    String? outingName,
    double? driverLat,
    double? driverLng,
    String? driverUpdatedAt,
    String? updatedAt,
    int? reservedSeats,
  }) =>
      Trip(
        id: id ?? this.id,
        userId: userId,
        ownerName: ownerName,
        type: type ?? this.type,
        fromName: fromName ?? this.fromName,
        fromLat: fromLat ?? this.fromLat,
        fromLng: fromLng ?? this.fromLng,
        toName: toName ?? this.toName,
        toLat: toLat ?? this.toLat,
        toLng: toLng ?? this.toLng,
        meetingPoint: meetingPoint ?? this.meetingPoint,
        departureAt: departureAt ?? this.departureAt,
        seats: seats ?? this.seats,
        price: price ?? this.price,
        notes: notes ?? this.notes,
        outingName: outingName ?? this.outingName,
        driverLat: driverLat ?? this.driverLat,
        driverLng: driverLng ?? this.driverLng,
        driverUpdatedAt: driverUpdatedAt ?? this.driverUpdatedAt,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        reservedSeats: reservedSeats ?? this.reservedSeats,
      );
}
