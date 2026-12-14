import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:campsense/features/tutorial/screens/guide_form_screen.dart';
import 'package:campsense/features/tutorial/providers/tutorial_provider.dart';
import 'package:campsense/features/tutorial/tutorial_strings.dart';
import 'in_memory_tutorial_repository.dart';

void main() {
  testWidgets('GuideFormScreen: tapping "+ Ajouter" twice shows 3 step fields',
      (tester) async {
    final repo = InMemoryTutorialRepository();

    // Set a large window so the form fits without scrolling
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      ChangeNotifierProvider<TutorialProvider>.value(
        value: TutorialProvider(repo),
        child: const MaterialApp(
          home: GuideFormScreen(),
        ),
      ),
    );

    // Initially 1 step field
    expect(find.text(TutorialStrings.formStepTitleLabel), findsOneWidget);

    // Tap "+ Ajouter" twice
    await tester.tap(find.text(TutorialStrings.formAddStep));
    await tester.pump();
    expect(find.text(TutorialStrings.formStepTitleLabel), findsNWidgets(2));

    await tester.tap(find.text(TutorialStrings.formAddStep));
    await tester.pump();
    expect(find.text(TutorialStrings.formStepTitleLabel), findsNWidgets(3));
  });
}
