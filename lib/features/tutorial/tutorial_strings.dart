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
}
