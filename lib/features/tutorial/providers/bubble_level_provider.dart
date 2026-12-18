import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/accelerometer_service.dart';
import '../services/tilt_calculator.dart';

/// Point de référence précédent (angle + status), conservé en mémoire seulement.
class PreviousPoint {
  final double totalAngle;
  final TiltStatus status;
  const PreviousPoint({required this.totalAngle, required this.status});
}

/// État du niveau à bulle.
class BubbleLevelState {
  final double lateral;
  final double longitudinal;
  final double total;
  final TiltStatus status;
  final Offset bubbleOffset;
  final bool isAvailable;
  final bool hasReading;
  final PreviousPoint? previousPoint;

  const BubbleLevelState({
    required this.lateral,
    required this.longitudinal,
    required this.total,
    required this.status,
    required this.bubbleOffset,
    required this.isAvailable,
    required this.hasReading,
    this.previousPoint,
  });

  // ignore: prefer_const_constructors
  factory BubbleLevelState.initial() => BubbleLevelState(
    lateral: 0,
    longitudinal: 0,
    total: 0,
    status: TiltStatus.flat,
    bubbleOffset: Offset.zero,
    isAvailable: true,
    hasReading: false,
  );
}

/// Provider pour le niveau à bulle.
///
/// Reçoit un [AccelerometerService] injectable (injectable pour les tests).
/// Applique un lissage exponentiel (alpha 0.2) sur x, y, z avant le calcul
/// des angles.
class BubbleLevelProvider extends ChangeNotifier {
  final AccelerometerService _service;
  StreamSubscription<TiltReading>? _subscription;

  // Lissage EMA (alpha 0.2)
  static const double _emaAlpha = 0.2;
  double? _emaX;
  double? _emaY;
  double? _emaZ;

  double _lateral = 0;
  double _longitudinal = 0;
  double _total = 0;
  TiltStatus _status = TiltStatus.flat;
  Offset _bubbleOffset = Offset.zero;
  bool _isAvailable = true;
  bool _hasReading = false;
  bool _hasError = false;
  PreviousPoint? _previousPoint;

  BubbleLevelProvider(this._service);

  double get lateral => _lateral;
  double get longitudinal => _longitudinal;
  double get total => _total;
  TiltStatus get status => _status;
  Offset get bubbleOffset => _bubbleOffset;
  bool get isAvailable => _isAvailable;
  bool get hasReading => _hasReading;
  bool get hasError => _hasError;
  PreviousPoint? get previousPoint => _previousPoint;

  /// Démarre l'abonnement au capteur et démarre le service.
  ///
  /// Le provider est l'unique propriétaire du cycle de vie du service :
  /// il s'abonne d'abord au stream, puis demande au service de démarrer
  /// (pour ne pas rater les premières lectures).
  void start() {
    if (_subscription != null) return;
    _subscription = _service.readings.listen(
      _applyReading,
      onError: (Object error) {
        _isAvailable = false;
        _hasError = true;
        if (kDebugMode) debugPrint('Accelerometer error: $error');
        notifyListeners();
      },
    );
    _service.start();
  }

  /// Arrête l'abonnement et arrête le service.
  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _service.stop();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  /// Recalibre : stocke la mesure courante comme point de référence (seulement
  /// si une lecture existe) et réinitialise le lissage pour qu'une nouvelle
  /// mesure reparte de zéro.
  void recalibrate() {
    if (!_hasReading) return;
    _previousPoint = PreviousPoint(
      totalAngle: _total,
      status: _status,
    );
    // Reset le lissage pour recommencer à zéro
    _emaX = null;
    _emaY = null;
    _emaZ = null;
    notifyListeners();
  }

  void _applyReading(TiltReading reading) {
    // Log de la première lecture en mode debug.
    if (!_hasReading && kDebugMode) {
      debugPrint(
        'Accelerometer first reading: ${reading.x}, '
        '${reading.y}, ${reading.z}',
      );
    }

    // Lissage exponentiel mobile (alpha 0.2)
    _emaX = _emaX == null
        ? reading.x
        : _emaAlpha * reading.x + (1 - _emaAlpha) * _emaX!;
    _emaY = _emaY == null
        ? reading.y
        : _emaAlpha * reading.y + (1 - _emaAlpha) * _emaY!;
    _emaZ = _emaZ == null
        ? reading.z
        : _emaAlpha * reading.z + (1 - _emaAlpha) * _emaZ!;

    final smoothed = AccelReading(_emaX!, _emaY!, _emaZ!);
    final result = calculateTilt(smoothed);
    final offset = calculateBubbleOffset(result.lateral, result.longitudinal);

    _lateral = result.lateral;
    _longitudinal = result.longitudinal;
    _total = result.total;
    _status = result.status;
    _bubbleOffset = Offset(offset.dx, offset.dy);
    _isAvailable = true;
    _hasError = false;
    _hasReading = true;

    notifyListeners();
  }
}
