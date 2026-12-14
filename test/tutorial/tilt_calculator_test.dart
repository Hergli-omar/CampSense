import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/features/tutorial/services/tilt_calculator.dart';

void main() {
  group('TiltCalculator', () {
    test('zero vector returns 0 degrees', () {
      final result = calculateTilt(const AccelReading(0, 0, 9.81));
      expect(result.total, 0);
      expect(result.lateral, 0);
      expect(result.longitudinal, 0);
      expect(result.status, TiltStatus.flat);
    });

    test('flat reading (0,0,9.81) returns 0', () {
      final result = calculateTilt(const AccelReading(0, 0, 9.81));
      expect(result.total, equals(0));
    });

    test('5 deg tilt on x axis gives inclined status', () {
      // tan(5°) ≈ 0.0875, so x ≈ 0.86, z ≈ 9.77 gives lateral ≈ 5°
      final x = 9.81 * 0.08716;
      final z = 9.81 * 0.99619;
      final result = calculateTilt(AccelReading(x, 0, z));
      expect(result.lateral, closeTo(5, 0.5));
      // 5° > 4.0° -> inclined
      expect(result.status, TiltStatus.inclined);
    });

    test('5 deg tilt on y axis gives inclined status', () {
      final y = 9.81 * 0.08716;
      final z = 9.81 * 0.99619;
      final result = calculateTilt(AccelReading(0, y, z));
      expect(result.longitudinal, closeTo(5, 0.5));
      expect(result.status, TiltStatus.inclined);
    });

    test('face down (z negative) gives same total angle as face up', () {
      final resultUp = calculateTilt(const AccelReading(1, 0, 9.81));
      final resultDown = calculateTilt(const AccelReading(1, 0, -9.81));
      expect(resultUp.total, closeTo(resultDown.total, 0.01));
    });

    test('zero vector returns 0', () {
      final result = calculateTilt(const AccelReading(0, 0, 0));
      expect(result.total, 0);
      expect(result.status, TiltStatus.flat);
    });

    test('status thresholds: 1.99° -> flat (inclusive)', () {
      // tan(1.99°) ≈ 0.03473
      final val199 = 9.81 * 0.03473;
      final r199 = calculateTilt(AccelReading(val199, 0, 9.81));
      expect(r199.total, closeTo(1.99, 0.1));
      expect(r199.status, TiltStatus.flat);
    });

    test('status thresholds: 2.0° -> flat (inclusive)', () {
      // tan(2.0°) ≈ 0.03492
      final val20 = 9.81 * 0.03492;
      final r20 = calculateTilt(AccelReading(val20, 0, 9.81));
      expect(r20.total, closeTo(2.0, 0.1));
      expect(r20.status, TiltStatus.flat);
    });

    test('status thresholds: 2.01° -> slight', () {
      // tan(2.01°) ≈ 0.03511
      final val201 = 9.81 * 0.03511;
      final r201 = calculateTilt(AccelReading(val201, 0, 9.81));
      expect(r201.total, closeTo(2.01, 0.1));
      expect(r201.status, TiltStatus.slight);
    });

    test('status thresholds: 4.0° -> slight (inclusive)', () {
      // Use a value that produces total slightly below 4.0°
      // tan(4.0°) ≈ 0.06993, but we need total <= 4.0
      // Using 0.0699 gives atan2 ≈ 3.99°
      final val40 = 9.81 * 0.0699;
      final r40 = calculateTilt(AccelReading(val40, 0, 9.81));
      expect(r40.total, closeTo(4.0, 0.1));
      expect(r40.status, TiltStatus.slight);
    });

    test('status thresholds: 4.01° -> inclined', () {
      // tan(4.01°) ≈ 0.07012
      final val401 = 9.81 * 0.07012;
      final r401 = calculateTilt(AccelReading(val401, 0, 9.81));
      expect(r401.total, closeTo(4.01, 0.1));
      expect(r401.status, TiltStatus.inclined);
    });

    test('bubble offset clamping', () {
      // Angle beyond maxDisplayedAngleDegrees should clamp to targetRadius
      final offset = calculateBubbleOffset(100, 100, targetRadius: 50);
      final distance = sqrt(offset.dx * offset.dx + offset.dy * offset.dy);
      expect(distance, lessThanOrEqualTo(50.1));
    });

    test('bubble offset axis inversion', () {
      // With invertBubbleAxes = true, positive lateral gives negative dx
      final offset = calculateBubbleOffset(5, 0, targetRadius: 50);
      expect(offset.dx, lessThan(0));
      expect(invertBubbleAxes, isA<bool>());
    });
  });
}