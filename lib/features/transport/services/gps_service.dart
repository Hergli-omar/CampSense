import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Position GPS simplifiée.
class GeoPoint {
  final double lat;
  final double lng;

  /// Précision horizontale en mètres (null si inconnue).
  final double? accuracy;
  const GeoPoint(this.lat, this.lng, {this.accuracy});
}

/// Capteur du module Transport : le GPS du téléphone.
///
/// Abstrait pour pouvoir être remplacé dans les tests.
abstract class GpsService {
  /// Position actuelle, ou `null` si le GPS est coupé / refusé.
  Future<GeoPoint?> currentPosition();

  /// Flux de positions (suivi du trajet en direct).
  Stream<GeoPoint> positionStream();
}

class GeolocatorGpsService implements GpsService {
  const GeolocatorGpsService();

  Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  @override
  Future<GeoPoint?> currentPosition() async {
    try {
      if (!await _ensurePermission()) return null;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return GeoPoint(p.latitude, p.longitude, accuracy: p.accuracy);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<GeoPoint> positionStream() async* {
    if (!await _ensurePermission()) return;
    yield* Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      ),
    ).map((p) => GeoPoint(p.latitude, p.longitude, accuracy: p.accuracy));
  }
}
