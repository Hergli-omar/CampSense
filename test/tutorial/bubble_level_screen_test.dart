import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/features/tutorial/screens/bubble_level_screen.dart';
import 'package:campsense/features/tutorial/services/accelerometer_service.dart';
import 'package:campsense/features/tutorial/tutorial_strings.dart';

/// Fake accelerometer service for widget testing.
class FakeAccelerometerService extends AccelerometerService {
  final StreamController<TiltReading> _controller =
      StreamController<TiltReading>.broadcast();
  bool _isAvailable = true;

  @override
  bool get isAvailable => _isAvailable;

  @override
  Stream<TiltReading> get readings => _controller.stream;

  @override
  void start() {}

  @override
  void stop() {}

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
  testWidgets('BubbleLevelScreen: waiting then reading shows the angle',
      (WidgetTester tester) async {
    final repo = FakeAccelerometerService();

    await tester.pumpWidget(
      MaterialApp(home: BubbleLevelScreen(service: repo)),
    );
    await tester.pump();

    // Before any reading: neutral waiting state, not "0,0° / Terrain plat".
    expect(find.text(TutorialStrings.bubbleLevelWaiting), findsNWidgets(2));
    expect(find.text(TutorialStrings.bubbleLevelStatusFlat), findsNothing);
    expect(find.text('0,0'), findsNothing);

    // Inject a flat reading.
    repo.inject(0, 0, 9.81);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    // After a reading: the angle and the flat status are shown.
    expect(find.text(TutorialStrings.bubbleLevelStatusFlat), findsOneWidget);
    expect(find.text('0,0'), findsNWidgets(3)); // total + lateral + longitudinal
    expect(find.text(TutorialStrings.bubbleLevelWaiting), findsNothing);
  });

  testWidgets('BubbleLevelScreen: sensor error shows unavailable message',
      (WidgetTester tester) async {
    final repo = FakeAccelerometerService();

    await tester.pumpWidget(
      MaterialApp(home: BubbleLevelScreen(service: repo)),
    );
    await tester.pump();

    // Inject an error.
    repo.injectError();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    // Should show unavailable message (2 times: status + footer).
    expect(
      find.text(TutorialStrings.bubbleLevelFooterUnavailable),
      findsNWidgets(2),
    );
    // Angles should show "—" (3 times: total, lateral, longitudinal).
    expect(find.text('—'), findsNWidgets(3));
  });
}
