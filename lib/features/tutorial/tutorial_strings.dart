import 'models/guide_options.dart';

/// Chaînes de caractères spécifiques au module Tutorial (Guides).
///
/// Tous les libellés français sont centralisés ici. Aucun texte en dur
/// ne doit apparaître dans les écrans ou les providers du module.
class TutorialStrings {
  // --- Catégories de guides ---
  static const String categoryInstallation = 'Installation';
  static const String categorySafety = 'Sécurité';
  static const String categoryEquipment = 'Matériel';

  // --- Niveaux de difficulté ---
  static const String difficultyBeginner = 'Débutant';
  static const String difficultyIntermediate = 'Intermédiaire';
  static const String difficultyAdvanced = 'Avancé';

  // --- Outils liés ---
  static const String toolBubbleLevel = 'Niveau à bulle';

  /// Retourne le libellé français associé à une clé de catégorie.
  static String categoryLabel(String key) {
    switch (key) {
      case GuideCategory.installation:
        return categoryInstallation;
      case GuideCategory.safety:
        return categorySafety;
      case GuideCategory.equipment:
      default:
        return categoryEquipment;
    }
  }

  /// Retourne le libellé français associé à une clé de difficulté.
  static String difficultyLabel(String key) {
    switch (key) {
      case GuideDifficulty.beginner:
        return difficultyBeginner;
      case GuideDifficulty.intermediate:
        return difficultyIntermediate;
      case GuideDifficulty.advanced:
      default:
        return difficultyAdvanced;
    }
  }

  /// Retourne le libellé français associé à une clé d'outil.
  /// Retourne '-' quand l'outil est null (guide sans outil lié).
  static String toolLabel(String? key) {
    if (key == null) return '-';
    switch (key) {
      case GuideTool.bubbleLevel:
        return toolBubbleLevel;
      default:
        return key;
    }
  }

  // ============================================================================
  // ÉCRAN D'ACCUEIL "GUIDES"
  // ============================================================================

  /// Surtitre de l'écran d'accueil.
  static const String tutorialHomeOvertitle = 'Guides';

  /// Titre de l'écran d'accueil.
  static const String tutorialHomeTitle = 'CampGuide';

  /// Texte d'aide (hint) du champ de recherche.
  static const String searchHint = 'Trouver un conseil';

  /// Petit tag affiché sur la fiche vedette quand un outil est lié.
  static const String tagBubbleLevel = 'AVEC NIVEAU À BULLE';

  /// Titre de la section listant les autres guides.
  static const String sectionLearn = 'À apprendre avant de partir';

  /// État vide quand aucun guide ne correspond aux filtres.
  static const String emptyState = 'Aucun guide trouvé';

  /// État d'erreur de chargement.
  static const String errorLoad = 'Impossible de charger les guides.';

  /// Bouton : ouvrir le niveau à bulle (à venir).
  static const String buttonOpenBubbleLevel = 'Ouvrir le niveau à bulle';

  /// Bouton : créer un guide (à venir).
  static const String buttonCreateGuide = '+ Créer un guide';

  /// Filtre "Mes guides" (guides de l'utilisateur connecté).
  static const String mineOnlyLabel = 'Mes guides';

  // ============================================================================
  // ÉCRAN DE DÉTAIL D'UN GUIDE
  // ============================================================================

  /// Ligne "Par {authorName}" affichée sous le titre du guide.
  static String authorLine(String authorName) => 'Par $authorName';

  /// Bouton : vérifier avec le niveau à bulle (à venir).
  static const String buttonVerifyBubbleLevel = 'Vérifier avec le niveau à bulle';

  /// Guide introuvable.
  static const String guideNotFound = 'Guide introuvable';

  // ============================================================================
  // FORMATTAGE (étapes / durée)
  // ============================================================================

  /// Nombre d'étapes avec accord français ("1 étape", "3 étapes").
  static String stepsCount(int count) =>
      count == 1 ? '1 étape' : '$count étapes';

  /// Durée en minutes ("4 min").
  static String durationMinutes(int minutes) => '$minutes min';
}
