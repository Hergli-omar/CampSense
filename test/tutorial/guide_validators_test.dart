import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/features/tutorial/models/guide_step.dart';
import 'package:campsense/features/tutorial/services/guide_validators.dart';
import 'package:campsense/features/tutorial/tutorial_strings.dart';

void main() {
  group('GuideValidators.title', () {
    test('returns null for a valid title', () {
      expect(GuideValidators.title('Mon guide'), isNull);
      expect(GuideValidators.title('  Espace  '), isNull);
    });

    test('returns error for empty title', () {
      expect(GuideValidators.title(''), TutorialStrings.errorRequired);
      expect(GuideValidators.title(null), TutorialStrings.errorRequired);
      expect(GuideValidators.title('   '), TutorialStrings.errorRequired);
    });

    test('returns error for title over 80 chars', () {
      expect(
        GuideValidators.title('A' * 81),
        TutorialStrings.errorTitleTooLong,
      );
      expect(GuideValidators.title('A' * 80), isNull);
    });
  });

  group('GuideValidators.durationMinutes', () {
    test('returns null for valid durations', () {
      expect(GuideValidators.durationMinutes('1'), isNull);
      expect(GuideValidators.durationMinutes('600'), isNull);
      expect(GuideValidators.durationMinutes('  15  '), isNull);
    });

    test('returns error for empty duration', () {
      expect(GuideValidators.durationMinutes(''), TutorialStrings.errorRequired);
      expect(GuideValidators.durationMinutes(null), TutorialStrings.errorRequired);
      expect(GuideValidators.durationMinutes('   '), TutorialStrings.errorRequired);
    });

    test('returns error for non-integer', () {
      expect(
        GuideValidators.durationMinutes('abc'),
        TutorialStrings.errorDurationInvalid,
      );
      expect(
        GuideValidators.durationMinutes('12.5'),
        TutorialStrings.errorDurationInvalid,
      );
    });

    test('returns error for out of range', () {
      expect(
        GuideValidators.durationMinutes('0'),
        TutorialStrings.errorDurationRange,
      );
      expect(
        GuideValidators.durationMinutes('601'),
        TutorialStrings.errorDurationRange,
      );
      expect(GuideValidators.durationMinutes('1'), isNull);
      expect(GuideValidators.durationMinutes('600'), isNull);
    });
  });

  group('GuideValidators.stepTitle', () {
    test('returns null for a valid step title', () {
      expect(GuideValidators.stepTitle('Vérifier le sol'), isNull);
    });

    test('returns error for empty step title', () {
      expect(GuideValidators.stepTitle(''), TutorialStrings.errorRequired);
      expect(GuideValidators.stepTitle(null), TutorialStrings.errorRequired);
    });

    test('returns error for step title over 80 chars', () {
      expect(
        GuideValidators.stepTitle('B' * 81),
        TutorialStrings.errorStepTitleTooLong,
      );
      expect(GuideValidators.stepTitle('B' * 80), isNull);
    });
  });

  group('GuideValidators.stepContent', () {
    test('returns null for valid step content', () {
      expect(GuideValidators.stepContent('Le sol doit être plat.'), isNull);
    });

    test('returns error for empty step content', () {
      expect(GuideValidators.stepContent(''), TutorialStrings.errorRequired);
      expect(GuideValidators.stepContent(null), TutorialStrings.errorRequired);
    });

    test('returns error for step content over 600 chars', () {
      expect(
        GuideValidators.stepContent('C' * 601),
        TutorialStrings.errorStepContentTooLong,
      );
      expect(GuideValidators.stepContent('C' * 600), isNull);
    });
  });

  group('GuideValidators.stepsList', () {
    test('returns null when at least one step exists', () {
      expect(
        GuideValidators.stepsList([const GuideStep(position: 1, title: 'T', content: 'C')]),
        isNull,
      );
    });

    test('returns error for empty steps list', () {
      expect(GuideValidators.stepsList([]), TutorialStrings.errorStepsRequired);
    });
  });
}
