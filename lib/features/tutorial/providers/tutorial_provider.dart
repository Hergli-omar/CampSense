import 'package:flutter/foundation.dart';
import '../data/tutorial_repository.dart';
import '../models/guide.dart';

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
}
