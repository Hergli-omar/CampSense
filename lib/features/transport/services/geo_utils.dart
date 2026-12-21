import 'dart:math' as math;

import '../models/place.dart';
import '../transport_strings.dart';

/// Calculs géographiques purs (hors-ligne, testables).
class GeoUtils {
  GeoUtils._();

  static const double _earthRadiusKm = 6371.0;

  /// Distance à vol d'oiseau (formule de Haversine), en kilomètres.
  static double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return _earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Distance routière estimée (vol d'oiseau × 1,3).
  static double roadKm(double lat1, double lng1, double lat2, double lng2) =>
      distanceKm(lat1, lng1, lat2, lng2) * 1.3;

  /// Durée estimée à 70 km/h de moyenne.
  static Duration estimatedDuration(double roadKm) =>
      Duration(minutes: (roadKm / 70 * 60).round());

  static String formatKm(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
    return '${km.round()} km';
  }

  static String formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    if (h == 0) return '$m min';
    return m == 0 ? '$h h' : '$h h ${m.toString().padLeft(2, '0')}';
  }

  static String formatPrice(double price) {
    if (price <= 0) return TransportStrings.free;
    final txt = price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(1).replaceAll('.', ',');
    return '$txt ${TransportStrings.currency}';
  }

  /// Lieu connu le plus proche d'une position.
  static Place nearestPlace(double lat, double lng) {
    Place best = TransportPlaces.all.first;
    double bestD = double.infinity;
    for (final p in TransportPlaces.all) {
      final d = distanceKm(lat, lng, p.lat, p.lng);
      if (d < bestD) {
        bestD = d;
        best = p;
      }
    }
    return best;
  }

  static double _rad(double deg) => deg * math.pi / 180;
}
