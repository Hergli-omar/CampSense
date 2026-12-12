import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/features/tutorial/models/guide.dart';
import 'package:campsense/features/tutorial/models/guide_options.dart';
import 'package:campsense/features/tutorial/models/guide_step.dart';
import 'package:campsense/features/tutorial/providers/tutorial_provider.dart';
import 'in_memory_tutorial_repository.dart';

Guide _guide({
  int? id,
  int? userId,
  required String title,
  String category = GuideCategory.installation,
  String difficulty = GuideDifficulty.beginner,
  int durationMinutes = 10,
  String? linkedTool,
  String createdAt = '2026-12-12T10:00:00.000Z',
  String updatedAt = '2026-12-12T10:00:00.000Z',
  List<GuideStep> steps = const [],
}) {
  return Guide(
    id: id,
    userId: userId,
    authorName: 'Azza Drissi',
    title: title,
    category: category,
    difficulty: difficulty,
    durationMinutes: durationMinutes,
    linkedTool: linkedTool,
    createdAt: createdAt,
    updatedAt: updatedAt,
    steps: steps,
  );
}

void main() {
  group('TutorialProvider', () {
    test('initial load returns guides sorted by created_at DESC', () async {
      final repo = InMemoryTutorialRepository();
      repo.seed(_guide(
        id: 1,
        title: 'Guide ancien',
        createdAt: '2026-12-01T10:00:00.000Z',
      ));
      repo.seed(_guide(
        id: 2,
        title: 'Guide récent',
        createdAt: '2026-12-12T10:00:00.000Z',
      ));

      final provider = TutorialProvider(repo);
      await provider.loadGuides(currentUserId: null);

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.guides, hasLength(2));
      expect(provider.guides.first.title, 'Guide récent');
    });

    test('search by title filters guides', () async {
      final repo = InMemoryTutorialRepository();
      repo.seed(_guide(id: 1, title: 'Monter une tente'));
      repo.seed(_guide(id: 2, title: 'Choisir un sol plat'));

      final provider = TutorialProvider(repo);
      await provider.loadGuides(currentUserId: null);
      await provider.setSearchQuery('tente');

      expect(provider.guides, hasLength(1));
      expect(provider.guides.first.title, 'Monter une tente');
      expect(provider.searchQuery, 'tente');
    });

    test('category filter keeps only matching guides', () async {
      final repo = InMemoryTutorialRepository();
      repo.seed(_guide(id: 1, title: 'Tente', category: GuideCategory.installation));
      repo.seed(_guide(id: 2, title: 'Terrain', category: GuideCategory.safety));

      final provider = TutorialProvider(repo);
      await provider.loadGuides(currentUserId: null);
      await provider.setCategory(GuideCategory.safety);

      expect(provider.guides, hasLength(1));
      expect(provider.guides.first.title, 'Terrain');
      expect(provider.selectedCategory, GuideCategory.safety);
    });

    test('tapping selected category clears the filter', () async {
      final repo = InMemoryTutorialRepository();
      repo.seed(_guide(id: 1, title: 'Tente', category: GuideCategory.installation));

      final provider = TutorialProvider(repo);
      await provider.loadGuides(currentUserId: null);
      await provider.toggleCategory(GuideCategory.installation);
      await provider.toggleCategory(GuideCategory.installation);

      expect(provider.selectedCategory, isNull);
      expect(provider.guides, hasLength(1));
    });

    test('mineOnly passes userId only when enabled', () async {
      final repo = InMemoryTutorialRepository();
      repo.seed(_guide(id: 1, title: 'Perso', userId: 7));
      repo.seed(_guide(id: 2, title: 'Officiel', userId: null));

      final provider = TutorialProvider(repo);

      // mineOnly désactivé : userId non transmis (null).
      await provider.loadGuides(currentUserId: 7);
      expect(repo.lastUserId, isNull);
      expect(provider.guides, hasLength(2));

      // mineOnly activé : userId transmis.
      await provider.setMineOnly(true);
      expect(repo.lastUserId, 7);
      expect(provider.guides, hasLength(1));
      expect(provider.guides.first.title, 'Perso');
      expect(provider.mineOnly, isTrue);
    });

    test('mineOnly without a connected user does not filter', () async {
      final repo = InMemoryTutorialRepository();
      repo.seed(_guide(id: 1, title: 'Perso', userId: 7));
      repo.seed(_guide(id: 2, title: 'Officiel', userId: null));

      final provider = TutorialProvider(repo);
      await provider.setMineOnly(true);
      await provider.loadGuides(currentUserId: null);

      expect(repo.lastUserId, isNull);
      expect(provider.guides, hasLength(2));
    });

    test('error handling: repository that throws sets errorMessage and releases loading', () async {
      final repo = ThrowingTutorialRepository();
      final provider = TutorialProvider(repo);

      await provider.loadGuides(currentUserId: null);

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.guides, isEmpty);
    });

    test('getGuide returns the guide with its steps ordered by position', () async {
      final repo = InMemoryTutorialRepository();
      repo.seed(_guide(
        id: 5,
        title: 'Guide détaillé',
        steps: [
          const GuideStep(position: 2, title: 'Deuxième', content: 'B'),
          const GuideStep(position: 1, title: 'Première', content: 'A'),
        ],
      ));

      final provider = TutorialProvider(repo);
      final guide = await provider.getGuide(5);

      expect(guide, isNotNull);
      expect(guide!.title, 'Guide détaillé');
      expect(guide.steps, hasLength(2));
      expect(guide.steps.first.title, 'Première');
      expect(guide.steps.last.title, 'Deuxième');
      expect(guide.stepCount, 2);
    });

    test('getGuide returns null for an unknown id', () async {
      final repo = InMemoryTutorialRepository();
      final provider = TutorialProvider(repo);

      final guide = await provider.getGuide(999);
      expect(guide, isNull);
    });
  });
}
