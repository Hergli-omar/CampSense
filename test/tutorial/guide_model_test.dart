import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/features/tutorial/models/guide.dart';
import 'package:campsense/features/tutorial/models/guide_step.dart';
import 'package:campsense/features/tutorial/models/guide_options.dart';
import 'package:campsense/features/tutorial/tutorial_strings.dart';

void main() {
  const now = '2026-12-12T10:00:00.000Z';
  const step = GuideStep(
    id: 1,
    guideId: 3,
    position: 2,
    title: 'Vérifier le sol',
    content: 'Le sol doit être plat et stable.',
  );

  group('GuideStep model', () {
    test('toMap omits id when id is null', () {
      final s = const GuideStep(position: 1, title: 'Titre', content: 'Contenu');
      final map = s.toMap();
      expect(map.containsKey('id'), isFalse);
      expect(map['guide_id'], isNull);
      expect(map['position'], 1);
      expect(map['title'], 'Titre');
      expect(map['content'], 'Contenu');
    });

    test('toMap includes id and guide_id when set', () {
      final map = step.toMap();
      expect(map['id'], 1);
      expect(map['guide_id'], 3);
      expect(map['position'], 2);
      expect(map['title'], 'Vérifier le sol');
      expect(map['content'], 'Le sol doit être plat et stable.');
    });

    test('fromMap restores all fields from a SQLite row', () {
      final restored = GuideStep.fromMap(step.toMap());
      expect(restored.id, step.id);
      expect(restored.guideId, step.guideId);
      expect(restored.position, step.position);
      expect(restored.title, step.title);
      expect(restored.content, step.content);
    });

    test('copyWith overrides only provided fields', () {
      final updated = step.copyWith(title: 'Nouveau titre');
      expect(updated.title, 'Nouveau titre');
      expect(updated.position, step.position);
      expect(updated.content, step.content);
      expect(updated.guideId, step.guideId);
      expect(updated.id, step.id);

      final same = step.copyWith();
      expect(same.id, step.id);
      expect(same.guideId, step.guideId);
      expect(same.position, step.position);
      expect(same.title, step.title);
      expect(same.content, step.content);
    });
  });

  group('Guide model', () {
    test('toMap includes all DB columns and excludes steps and stepCount', () {
      final guide = const Guide(
        id: 3,
        userId: 5,
        authorName: 'Azza Drissi',
        title: 'Mon guide',
        category: GuideCategory.installation,
        difficulty: GuideDifficulty.beginner,
        durationMinutes: 12,
        linkedTool: GuideTool.bubbleLevel,
        createdAt: now,
        updatedAt: now,
        steps: [step],
        stepCount: 3,
      );
      final map = guide.toMap();
      expect(map['id'], 3);
      expect(map['user_id'], 5);
      expect(map['author_name'], 'Azza Drissi');
      expect(map['title'], 'Mon guide');
      expect(map['category'], GuideCategory.installation);
      expect(map['difficulty'], GuideDifficulty.beginner);
      expect(map['duration_minutes'], 12);
      expect(map['linked_tool'], GuideTool.bubbleLevel);
      expect(map['created_at'], now);
      expect(map['updated_at'], now);
      expect(map.containsKey('steps'), isFalse);
      expect(map.containsKey('step_count'), isFalse);
      expect(map.containsKey('stepCount'), isFalse);
    });

    test('toMap omits user_id for an official guide (userId null)', () {
      final guide = const Guide(
        authorName: 'CampSense',
        title: 'Guide officiel',
        category: GuideCategory.safety,
        difficulty: GuideDifficulty.intermediate,
        durationMinutes: 6,
        createdAt: now,
        updatedAt: now,
      );
      final map = guide.toMap();
      expect(map.containsKey('user_id'), isFalse);
      expect(map['author_name'], 'CampSense');
    });

    test('fromMap restores a guide with its steps', () {
      final guide = const Guide(
        id: 3,
        userId: 5,
        authorName: 'Azza Drissi',
        title: 'Mon guide',
        category: GuideCategory.installation,
        difficulty: GuideDifficulty.beginner,
        durationMinutes: 12,
        linkedTool: GuideTool.bubbleLevel,
        createdAt: now,
        updatedAt: now,
        steps: [step],
        stepCount: 3,
      );
      final restored = Guide.fromMap(guide.toMap(), steps: [step]);
      expect(restored.id, 3);
      expect(restored.userId, 5);
      expect(restored.authorName, 'Azza Drissi');
      expect(restored.title, 'Mon guide');
      expect(restored.category, GuideCategory.installation);
      expect(restored.difficulty, GuideDifficulty.beginner);
      expect(restored.durationMinutes, 12);
      expect(restored.linkedTool, GuideTool.bubbleLevel);
      expect(restored.createdAt, now);
      expect(restored.updatedAt, now);
      expect(restored.steps, hasLength(1));
      expect(restored.steps.first.title, 'Vérifier le sol');
    });

    test('fromMap reads optional step_count when present', () {
      final map = <String, dynamic>{
        'id': 1,
        'author_name': 'A',
        'title': 'T',
        'category': 'installation',
        'difficulty': 'beginner',
        'duration_minutes': 5,
        'created_at': now,
        'updated_at': now,
        'step_count': 7,
      };
      final restored = Guide.fromMap(map);
      expect(restored.stepCount, 7);
    });

    test('fromMap defaults stepCount to 0 when step_count is absent', () {
      final map = <String, dynamic>{
        'author_name': 'A',
        'title': 'T',
        'category': 'installation',
        'difficulty': 'beginner',
        'duration_minutes': 5,
        'created_at': now,
        'updated_at': now,
      };
      final restored = Guide.fromMap(map);
      expect(restored.stepCount, 0);
      expect(restored.steps, isEmpty);
    });

    test('copyWith updates only specified fields', () {
      final guide = const Guide(
        id: 1,
        userId: 2,
        authorName: 'Azza',
        title: 'Ancien titre',
        category: GuideCategory.installation,
        difficulty: GuideDifficulty.beginner,
        durationMinutes: 10,
        createdAt: now,
        updatedAt: now,
      );
      final updated = guide.copyWith(
        title: 'Nouveau titre',
        durationMinutes: 20,
        difficulty: GuideDifficulty.advanced,
      );
      expect(updated.title, 'Nouveau titre');
      expect(updated.durationMinutes, 20);
      expect(updated.difficulty, GuideDifficulty.advanced);
      expect(updated.id, guide.id);
      expect(updated.userId, guide.userId);
      expect(updated.authorName, guide.authorName);
      expect(updated.category, guide.category);
      expect(updated.createdAt, guide.createdAt);
      expect(updated.updatedAt, guide.updatedAt);
    });

    test('default steps is empty list and default stepCount is 0', () {
      final guide = const Guide(
        authorName: 'Azza',
        title: 'T',
        category: GuideCategory.equipment,
        difficulty: GuideDifficulty.beginner,
        durationMinutes: 5,
        createdAt: now,
        updatedAt: now,
      );
      expect(guide.steps, isEmpty);
      expect(guide.stepCount, 0);
      expect(guide.userId, isNull);
      expect(guide.linkedTool, isNull);
    });
  });

  group('Guide options and French labels', () {
    test('options expose English keys and TutorialStrings translates them', () {
      expect(GuideCategory.values, [GuideCategory.installation, GuideCategory.safety, GuideCategory.equipment]);
      expect(GuideDifficulty.values, [GuideDifficulty.beginner, GuideDifficulty.intermediate, GuideDifficulty.advanced]);
      expect(GuideTool.values, [GuideTool.bubbleLevel]);

      expect(TutorialStrings.categoryLabel(GuideCategory.installation), 'Installation');
      expect(TutorialStrings.categoryLabel(GuideCategory.safety), 'Sécurité');
      expect(TutorialStrings.categoryLabel(GuideCategory.equipment), 'Matériel');

      expect(TutorialStrings.difficultyLabel(GuideDifficulty.beginner), 'Débutant');
      expect(TutorialStrings.difficultyLabel(GuideDifficulty.intermediate), 'Intermédiaire');
      expect(TutorialStrings.difficultyLabel(GuideDifficulty.advanced), 'Avancé');

      expect(TutorialStrings.toolLabel(GuideTool.bubbleLevel), 'Niveau à bulle');
      expect(TutorialStrings.toolLabel(null), '-');
    });
  });
}
