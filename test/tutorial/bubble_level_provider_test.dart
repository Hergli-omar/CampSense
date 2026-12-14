import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/features/tutorial/providers/bubble_level_provider.dart';
import 'package:campsense/features/tutorial/services/accelerometer_service.dart';
import 'package:campsense/features/tutorial/services/tilt_calculator.dart';

/// Fake accelerometer service using a broadcast stream for testing.
class FakeAccelerometerService extends AccelerometerService {
  final StreamController<TiltReading> _controller =
      StreamController<TiltReading>.broadcast();
  bool _isAvailable = true;
  int startCalls = 0;
  int stopCalls = 0;

  @override
  bool get isAvailable => _isAvailable;

  @override
  Stream<TiltReading> get readings => _controller.stream;

  @override
  void start() {
    startCalls++;
  }

  @override
  void stop() {
    stopCalls++;
  }

  @override
  void dispose() {
    _controller.close();
  }

  void inject(double x, double y, double z) {
    _controller.add(TiltReading(x, y, z));
  }

  void injectError() {
    _isAvailable = false;
    _controller.addError(Exception('sensor error'));
  }
}

void main() {
  group('BubbleLevelProvider', () {
    test('readings update the state', () async {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      provider.start();
      repo.inject(0, 0, 9.81);
      await pumpEventQueue();

      expect(provider.hasReading, isTrue);
      expect(provider.isAvailable, isTrue);
      expect(provider.total, closeTo(0, 0.1));
      expect(provider.status, TiltStatus.flat);

      provider.dispose();
    });

    test('start calls service.start exactly once, second start is a no-op', () {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      provider.start();
      expect(repo.startCalls, 1);

      // A second start() must not re-subscribe nor restart the service.
      provider.start();
      expect(repo.startCalls, 1);

      provider.dispose();
    });

    test('stop calls service.stop', () {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      provider.start();
      provider.stop();
      expect(repo.stopCalls, 1);

      // Starting again after a stop re-subscribes and restarts the service.
      provider.start();
      expect(repo.startCalls, 2);

      provider.dispose();
    });

    test('smoothing converges', () async {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      provider.start();

      // Inject multiple readings to converge the EMA
      for (int i = 0; i < 10; i++) {
        repo.inject(1, 0, 9.81);
      }
      await pumpEventQueue();

      // atan2(1, 9.81) ≈ 5.8°
      expect(provider.lateral, closeTo(5.8, 1.0));

      provider.dispose();
    });

    test('recalibrate stores previousPoint only when a reading exists', () async {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      // No reading yet - recalibrate should not store previousPoint
      provider.recalibrate();
      expect(provider.previousPoint, isNull);

      // Add a reading
      provider.start();
      repo.inject(1, 0, 9.81);
      await pumpEventQueue();
      expect(provider.hasReading, isTrue);

      // Now recalibrate should store previousPoint
      provider.recalibrate();
      expect(provider.previousPoint, isNotNull);
      expect(provider.previousPoint!.totalAngle, closeTo(5.8, 1.0));

      provider.dispose();
    });

    test('recalibrate resets smoothing', () async {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      provider.start();
      repo.inject(1, 0, 9.81);
      await pumpEventQueue();

      provider.recalibrate();

      // After recalibrate, EMA is reset; next reading starts fresh
      repo.inject(0, 0, 9.81);
      await pumpEventQueue();
      expect(provider.lateral, closeTo(0, 0.5));

      provider.dispose();
    });

    test('error sets isAvailable false', () async {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      provider.start();
      repo.injectError();
      // Stream errors are delivered asynchronously: wait for the event queue
      // so the provider's onError handler has actually run.
      await pumpEventQueue();

      expect(provider.isAvailable, isFalse);
      expect(provider.hasError, isTrue);

      provider.dispose();
    });

    test('dispose cancels subscription', () async {
      final repo = FakeAccelerometerService();
      final provider = BubbleLevelProvider(repo);

      provider.start();
      // A subscription is active but no reading has arrived yet.
      expect(provider.hasReading, isFalse);

      provider.dispose();
      // After dispose, no readings should be processed anymore.
      repo.inject(1, 0, 9.81);
      await pumpEventQueue();
      expect(provider.lateral, 0); // Should not have changed
      expect(provider.hasReading, isFalse);
    });
  });
}
