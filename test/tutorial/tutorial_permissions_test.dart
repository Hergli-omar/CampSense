import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/features/tutorial/models/guide.dart';
import 'package:campsense/features/tutorial/models/guide_options.dart';
import 'package:campsense/features/tutorial/services/tutorial_permissions.dart';

void main() {
  const now = '2026-12-12T10:00:00.000Z';

  Guide userGuide({required int userId}) => Guide(
        id: 42,
        userId: userId,
        authorName: 'Azza Drissi',
        title: 'Mon guide personnel',
        category: GuideCategory.installation,
        difficulty: GuideDifficulty.beginner,
        durationMinutes: 10,
        createdAt: now,
        updatedAt: now,
      );

  const officialGuide = Guide(
    authorName: 'CampSense',
    title: 'Guide officiel',
    category: GuideCategory.safety,
    difficulty: GuideDifficulty.intermediate,
    durationMinutes: 6,
    createdAt: now,
    updatedAt: now,
  );

  group('TutorialPermissions', () {
    test('owner can modify their own guide', () {
      expect(TutorialPermissions.canModify(userGuide(userId: 7), 7), isTrue);
    });

    test('another user cannot modify a guide they do not own', () {
      expect(TutorialPermissions.canModify(userGuide(userId: 7), 8), isFalse);
    });

    test('official guide (userId null) cannot be modified by anyone', () {
      expect(TutorialPermissions.canModify(officialGuide, 7), isFalse);
      expect(TutorialPermissions.canModify(officialGuide, null), isFalse);
    });

    test('logged-out user (currentUserId null) cannot modify any guide', () {
      expect(TutorialPermissions.canModify(userGuide(userId: 7), null), isFalse);
    });
  });
}
