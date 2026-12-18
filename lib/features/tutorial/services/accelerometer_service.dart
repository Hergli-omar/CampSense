import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Lecture d'accéléromètre brute (m/s²).
class TiltReading {
  final double x;
  final double y;
  final double z;
  const TiltReading(this.x, this.y, this.z);
}

/// Contrat abstrait pour le service d'accéléromètre.
abstract class AccelerometerService {
  Stream<TiltReading> get readings;

  bool get isAvailable;

  void start();

  void stop();

  void dispose();
}

/// Implémentation avec le package sensors_plus.
///
/// Transmet les erreurs du stream vers les abonnés (le doit les gérer pour
/// afficher un état "indisponible").
class SensorsPlusAccelerometerService implements AccelerometerService {
  StreamSubscription<AccelerometerEvent>? _subscription;
  final StreamController<TiltReading> _controller =
      StreamController<TiltReading>.broadcast();

  bool _isAvailable = true;
  bool _hasStarted = false;
  bool _firstReading = true;

  SensorsPlusAccelerometerService();

  @override
  bool get isAvailable => _isAvailable;

  @override
  Stream<TiltReading> get readings => _controller.stream;

  @override
  void start() {
    if (_hasStarted) return;
    _hasStarted = true;
    try {
      _subscription = accelerometerEventStream().listen(
        (event) {
          final reading = TiltReading(event.x, event.y, event.z);
          if (_firstReading) {
            _firstReading = false;
            if (kDebugMode) {
              debugPrint(
                'Accelerometer first reading: ${reading.x}, '
                '${reading.y}, ${reading.z}',
              );
            }
          }
          _isAvailable = true;
          _controller.add(reading);
        },
        onError: (error) {
          _isAvailable = false;
          if (kDebugMode) debugPrint('Accelerometer error: $error');
          _controller.addError(error);
        },
        cancelOnError: false,
      );
    } catch (e) {
      _isAvailable = false;
      if (kDebugMode) debugPrint('Accelerometer error: $e');
      _controller.addError(e);
    }
  }

  @override
  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _hasStarted = false;
  }

  @override
  void dispose() {
    stop();
    _controller.close();
  }
}
