import 'dart:math';

/// Seuil de tolérance en degrés pour considérer le sol comme plat.
/// Valeur unique, centralisée pour pouvoir être remplacée par une valeur
/// provenant du guide lui-même plus tard.
const double guideToleranceDegrees = 2.0;

/// Angle maximal affiché pour le déplacement de la bulle (clamp).
const double maxDisplayedAngleDegrees = 10.0;

/// Constante pour inverser les axes si la bulle se déplace du mauvais côté
/// sur un appareil réel. Une bulle de niveau à bulle se déplace vers le
/// côté relevé.
const bool invertBubbleAxes = true;

/// Statut d'inclinaison du sol.
enum TiltStatus { flat, slight, inclined }

/// Lecture brute d'accéléromètre (m/s²).
class AccelReading {
  final double x;
  final double y;
  final double z;
  const AccelReading(this.x, this.y, this.z);
}

/// Résultat du calcul d'inclinaison à partir d'une lecture d'accéléromètre.
class TiltResult {
  /// Rotation latérale autour de l'axe X (degré).
  final double lateral;
  /// Rotation longitudinale autour de l'axe Y (degré).
  final double longitudinal;
  /// Inclinaison totale (degré).
  final double total;
  /// Statut d'inclinaison déduit du total.
  final TiltStatus status;

  const TiltResult({
    required this.lateral,
    required this.longitudinal,
    required this.total,
    required this.status,
  });
}

/// Déplacement de la bulle par rapport au centre, en degrés clampés.
class BubbleOffset {
  final double dx;
  final double dy;
  const BubbleOffset(this.dx, this.dy);
}

/// Calcule les angles d'inclinaison (latéral, longitudinal, total) à partir
/// d'une lecture d'accéléromètre. Retourne 0 pour un vecteur quasi nul.
TiltResult calculateTilt(AccelReading reading) {
  final x = reading.x;
  final y = reading.y;
  final z = reading.z;

  final magnitudeSq = x * x + y * y + z * z;
  if (magnitudeSq < 0.0001) {
    return const TiltResult(
      lateral: 0,
      longitudinal: 0,
      total: 0,
      status: TiltStatus.flat,
    );
  }

  final absZ = z.abs();

  final lateral = atan2(x, absZ) * 180 / pi;
  final longitudinal = atan2(y, absZ) * 180 / pi;
  final total = atan2(sqrt(x * x + y * y), absZ) * 180 / pi;

  final status = _statusFromTotal(total);

  return TiltResult(
    lateral: lateral,
    longitudinal: longitudinal,
    total: total,
    status: status,
  );
}

TiltStatus _statusFromTotal(double total) {
  if (total <= guideToleranceDegrees) return TiltStatus.flat;
  if (total <= 4.0) return TiltStatus.slight;
  return TiltStatus.inclined;
}

/// Calcule le décalage de la bulle à partir des angles latéral et longitudinal.
/// Chaque angle est clampé à ±[maxDisplayedAngleDegrees] puis ramené dans
/// l'intervalle [-targetRadius, targetRadius]. La constante [invertBubbleAxes]
/// permet d'inverser les axes si la bulle va du mauvais côté.
BubbleOffset calculateBubbleOffset(double lateral, double longitudinal,
    {double targetRadius = 1.0}) {
  final clampedLateral =
      lateral.clamp(-maxDisplayedAngleDegrees, maxDisplayedAngleDegrees);
  final clampedLongitudinal = longitudinal.clamp(
      -maxDisplayedAngleDegrees, maxDisplayedAngleDegrees);

  final dx = (invertBubbleAxes ? -clampedLateral : clampedLateral) /
      maxDisplayedAngleDegrees *
      targetRadius;
  final dy = (invertBubbleAxes ? -clampedLongitudinal : clampedLongitudinal) /
      maxDisplayedAngleDegrees *
      targetRadius;

  // Clamp au rayon cible
  final distance = sqrt(dx * dx + dy * dy);
  if (distance > targetRadius && distance > 0) {
    final scale = targetRadius / distance;
    return BubbleOffset(dx * scale, dy * scale);
  }

  return BubbleOffset(dx, dy);
}
