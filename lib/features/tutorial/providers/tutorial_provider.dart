import 'package:flutter/foundation.dart';
import '../../../core/utils/date_format_fr.dart';
import '../data/tutorial_repository.dart';
import '../models/guide.dart';
import '../models/guide_step.dart';
import '../services/tutorial_permissions.dart';
import '../tutorial_strings.dart';

/// Provider de l'écran d'accueil et de détail du module Guides.
///
/// État : liste des guides, chargement, erreur, recherche, catégorie et
/// filtre "Mes guides". Toute la persistence passe par [TutorialRepository].
class TutorialProvider extends ChangeNotifier {
  final TutorialRepository _repository;

  int? _lastUserId;
  List<Guide> _guides = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedCategory; // null = toutes
  bool _mineOnly = false;

  TutorialProvider(this._repository);

  /// Guides filtrés (recherche, catégorie, "mes guides") déjà triés par le
  /// dépôt (created_at DESC).
  List<Guide> get guides => List.unmodifiable(_guides);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  bool get mineOnly => _mineOnly;

  /// Charge les guides selon les filtres en cours.
  ///
  /// [currentUserId] est transmis au dépôt uniquement quand [mineOnly] est
  /// vrai (guides de l'utilisateur connecté).
  Future<void> loadGuides({required int? currentUserId}) async {
    _lastUserId = currentUserId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userId = _mineOnly ? currentUserId : null;
      _guides = await _repository.getGuides(
        query: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
        category: _selectedCategory,
        userId: userId,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Met à jour la recherche et recharge (debounce géré par l'écran).
  Future<void> setSearchQuery(String query) async {
    if (_searchQuery == query) return;
    _searchQuery = query;
    await loadGuides(currentUserId: _lastUserId);
  }

  /// Met à jour le filtre de catégorie (null = toutes) et recharge.
  Future<void> setCategory(String? category) async {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    await loadGuides(currentUserId: _lastUserId);
  }

  /// Sélectionne [category] si elle n'est pas active, la désactive sinon.
  Future<void> toggleCategory(String category) async {
    if (_selectedCategory == category) {
      await setCategory(null);
    } else {
      await setCategory(category);
    }
  }

  /// Active/désactive le filtre "Mes guides" et recharge.
  Future<void> setMineOnly(bool value) async {
    if (_mineOnly == value) return;
    _mineOnly = value;
    await loadGuides(currentUserId: _lastUserId);
  }

  /// Récupère un guide par son identifiant (avec ses étapes).
  Future<Guide?> getGuide(int id) async {
    return await _repository.getGuideById(id);
  }

  /// Crée un nouveau guide et ses étapes en une transaction.
  ///
  /// Retourne `null` avec [errorMessage] si [currentUserId] est null.
  /// Renumérote les positions des étapes à partir de 1.
  /// Recharge la liste en cas de succès.
  Future<Guide?> createGuide({
    required int? currentUserId,
    required String authorName,
    required String title,
    required String category,
    required String difficulty,
    required int durationMinutes,
    String? linkedTool,
    required List<GuideStep> steps,
  }) async {
    if (currentUserId == null) {
      _errorMessage = TutorialStrings.errorUserNotLoggedIn;
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateFormatFr.toIso(DateTime.now());
      final sortedSteps = steps.toList()
        ..sort((a, b) => a.position.compareTo(b.position));
      final renumberedSteps = sortedSteps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        return GuideStep(
          position: index + 1,
          title: step.title.trim(),
          content: step.content.trim(),
        );
      }).toList();

      final guide = Guide(
        userId: currentUserId,
        authorName: authorName.trim(),
        title: title.trim(),
        category: category,
        difficulty: difficulty,
        durationMinutes: durationMinutes,
        linkedTool: linkedTool,
        createdAt: now,
        updatedAt: now,
        steps: renumberedSteps,
      );

      final created = await _repository.createGuide(guide);
      await loadGuides(currentUserId: currentUserId);
      return created;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Met à jour un guide existant (une transaction).
  ///
  /// Retourne `false` avec [errorMessage] si l'utilisateur n'a pas le droit
  /// de modifier le guide (vérifié via [TutorialPermissions.canModify]).
  /// Conserve id, userId, authorName et createdAt du guide stocké.
  /// Recharge la liste en cas de succès.
  Future<bool> updateGuide({
    required int? currentUserId,
    required Guide guide,
  }) async {
    if (guide.id == null) {
      _errorMessage = TutorialStrings.guideNotFound;
      return false;
    }

    final existing = await _repository.getGuideById(guide.id!);
    if (existing == null) {
      _errorMessage = TutorialStrings.guideNotFound;
      return false;
    }

    if (!TutorialPermissions.canModify(existing, currentUserId)) {
      _errorMessage = TutorialStrings.errorNotOwner;
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateFormatFr.toIso(DateTime.now());
      final sortedSteps = guide.steps.toList()
        ..sort((a, b) => a.position.compareTo(b.position));
      final renumberedSteps = sortedSteps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        return GuideStep(
          position: index + 1,
          title: step.title.trim(),
          content: step.content.trim(),
        );
      }).toList();

      final updated = existing.copyWith(
        title: guide.title.trim(),
        category: guide.category,
        difficulty: guide.difficulty,
        durationMinutes: guide.durationMinutes,
        linkedTool: guide.linkedTool,
        updatedAt: now,
        steps: renumberedSteps,
      );

      await _repository.updateGuide(updated);
      await loadGuides(currentUserId: currentUserId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Supprime un guide (et ses étapes par cascade).
  ///
  /// Retourne `false` avec [errorMessage] si l'utilisateur n'a pas le droit
  /// de supprimer le guide (vérifié via [TutorialPermissions.canModify]).
  /// Recharge la liste en cas de succès.
  Future<bool> deleteGuide({
    required int? currentUserId,
    required int guideId,
  }) async {
    final existing = await _repository.getGuideById(guideId);
    if (existing == null) {
      _errorMessage = TutorialStrings.guideNotFound;
      return false;
    }

    if (!TutorialPermissions.canModify(existing, currentUserId)) {
      _errorMessage = TutorialStrings.errorNotOwner;
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteGuide(guideId);
      await loadGuides(currentUserId: currentUserId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
