import 'package:campsense/features/tutorial/data/tutorial_repository.dart';
import 'package:campsense/features/tutorial/models/guide.dart';
import 'package:campsense/features/tutorial/models/guide_step.dart';

/// Faux dépôt de guides conservé en mémoire, pour les tests unitaires du
/// provider Tutorial sans base de données SQLite.
class InMemoryTutorialRepository implements TutorialRepository {
  final Map<int, Guide> _guides = {};
  final Map<int, List<GuideStep>> _stepsByGuide = {};
  int _nextId = 1;

  /// Dernier [userId] reçu par [getGuides] (utile pour vérifier le filtre
  /// "Mes guides").
  int? get lastUserId => _lastUserId;
  int? _lastUserId;

  void seed(Guide guide, {List<GuideStep> steps = const []}) {
    final id = guide.id ?? _nextId++;
    final stepList = steps.isNotEmpty ? steps : List<GuideStep>.from(guide.steps);
    _guides[id] = guide.copyWith(id: id);
    _stepsByGuide[id] = stepList
      ..sort((a, b) => a.position.compareTo(b.position));
  }

  @override
  Future<List<Guide>> getGuides({
    String? query,
    String? category,
    int? userId,
  }) async {
    _lastUserId = userId;
    var result = _guides.values.where((g) {
      if (query != null && query.isNotEmpty) {
        return g.title.toLowerCase().contains(query.toLowerCase());
      }
      return true;
    }).where((g) {
      if (category != null && category.isNotEmpty) {
        return g.category == category;
      }
      return true;
    }).where((g) {
      if (userId != null) {
        return g.userId == userId;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return result.map((g) {
      final steps = List<GuideStep>.from(_stepsByGuide[g.id] ?? const []);
      return g.copyWith(steps: steps, stepCount: steps.length);
    }).toList();
  }

  @override
  Future<Guide?> getGuideById(int id) async {
    final guide = _guides[id];
    if (guide == null) return null;
    final steps = List<GuideStep>.from(_stepsByGuide[id] ?? const [])
      ..sort((a, b) => a.position.compareTo(b.position));
    return guide.copyWith(steps: steps, stepCount: steps.length);
  }

  @override
  Future<Guide> createGuide(Guide guide) async {
    final id = _nextId++;
    final created = guide.copyWith(id: id);
    _guides[id] = created;
    _stepsByGuide[id] = guide.steps
        .map((s) => s.copyWith(guideId: id))
        .toList();
    return created.copyWith(
      steps: guide.steps.map((s) => s.copyWith(guideId: id)).toList(),
    );
  }

  @override
  Future<int> updateGuide(Guide guide) async {
    if (guide.id == null || !_guides.containsKey(guide.id)) return 0;
    _guides[guide.id!] = guide;
    _stepsByGuide[guide.id!] = guide.steps
        .map((s) => s.copyWith(guideId: guide.id))
        .toList();
    return 1;
  }

  @override
  Future<int> deleteGuide(int id) async {
    final existed = _guides.remove(id) != null;
    _stepsByGuide.remove(id);
    return existed ? 1 : 0;
  }
}

/// Dépôt qui lève systématiquement une exception, pour tester la gestion
/// d'erreur du provider.
class ThrowingTutorialRepository implements TutorialRepository {
  @override
  Future<List<Guide>> getGuides({String? query, String? category, int? userId}) async {
    throw Exception('boom');
  }

  @override
  Future<Guide?> getGuideById(int id) async => throw Exception('boom');

  @override
  Future<Guide> createGuide(Guide guide) async => throw Exception('boom');

  @override
  Future<int> updateGuide(Guide guide) async => throw Exception('boom');

  @override
  Future<int> deleteGuide(int id) async => throw Exception('boom');
}
