import 'models/guide_options.dart';
import '../../../core/constants/strings.dart';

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

  // ============================================================================
  // VALIDATION
  // ============================================================================

  /// Erreur : champ obligatoire.
  static const String errorRequired = CommonStrings.errorFieldRequired;

  /// Erreur : titre trop long (max 80).
  static const String errorTitleTooLong = 'Le titre doit contenir au plus 80 caractères.';

  /// Erreur : durée invalide (non entier).
  static const String errorDurationInvalid = 'Veuillez saisir un nombre entier de minutes.';

  /// Erreur : durée hors limites (1–600).
  static const String errorDurationRange = 'La durée doit être comprise entre 1 et 600 minutes.';

  /// Erreur : titre d'étape trop long (max 80).
  static const String errorStepTitleTooLong = 'Le titre de l\'étape doit contenir au plus 80 caractères.';

  /// Erreur : contenu d'étape trop long (max 600).
  static const String errorStepContentTooLong = 'Le contenu de l\'étape doit contenir au plus 600 caractères.';

  /// Erreur : au moins une étape requise.
  static const String errorStepsRequired = 'Un guide doit contenir au moins une étape.';

  /// Erreur : utilisateur non connecté.
  static const String errorUserNotLoggedIn = 'Utilisateur non connecté.';

  /// Erreur : vous n\'êtes pas le propriétaire de ce guide.
  static const String errorNotOwner = 'Vous n\'êtes pas le propriétaire de ce guide.';

  // ============================================================================
  // ÉCRAN DE FORMULAIRE (création / modification)
  // ============================================================================

  /// Titre : créer un guide.
  static const String formTitleCreate = 'Créer un guide';

  /// Titre : modifier un guide.
  static const String formTitleEdit = 'Modifier le guide';

  /// Champ : titre du guide.
  static const String formTitleLabel = 'Titre du guide';

  /// Hint : titre du guide.
  static const String formTitleHint = 'Ex. Monter une tente sous la pluie';

  /// Champ : catégorie.
  static const String formCategoryLabel = 'Catégorie';

  /// Champ : difficulté.
  static const String formDifficultyLabel = 'Difficulté';

  /// Champ : durée.
  static const String formDurationLabel = 'Durée (min)';

  /// Hint : durée.
  static const String formDurationHint = 'Ex. 15';

  /// Champ : outil intégré.
  static const String formToolLabel = 'Outil intégré';

  /// Valeur : aucun outil.
  static const String formToolNone = 'Aucun';

  /// Section : étapes du guide.
  static const String formStepsSection = 'Étapes du guide';

  /// Bouton : ajouter une étape.
  static const String formAddStep = ' Ajouter';

  /// Bouton : supprimer une étape.
  static const String formRemoveStep = 'Supprimer';

  /// Champ : titre de l'étape.
  static const String formStepTitleLabel = 'Titre de l\'étape';

  /// Hint : titre de l'étape.
  static const String formStepTitleHint = 'Ex. Vérifier le sol';

  /// Champ : contenu de l'étape.
  static const String formStepContentLabel = 'Contenu';

  /// Hint : contenu de l'étape.
  static const String formStepContentHint = 'Décrivez l\'étape...';

  // ============================================================================
  // ACTIONS
  // ============================================================================

  /// Bouton : publier le guide (création).
  static const String formPublishButton = 'Publier le guide';

  /// Bouton : enregistrer le guide (modification).
  static const String formSaveButton = 'Enregistrer le guide';

  /// Bouton : annuler la création.
  static const String formCancelCreateButton = 'Annuler la création';

  /// Bouton : abandonner les modifications.
  static const String formCancelEditButton = 'Abandonner les modifications';

  /// Message de confirmation d'abandon des modifications.
  static const String formCancelConfirmMessage =
      'Les modifications non enregistrées seront perdues.';

  // ============================================================================
  // SNACKBARS
  // ============================================================================

  /// Confirmation : guide publié.
  static const String snackbarGuidePublished = 'Guide publié';

  /// Confirmation : guide enregistré.
  static const String snackbarGuideSaved = 'Guide enregistré';

  /// Confirmation : guide supprimé.
  static const String snackbarGuideDeleted = 'Guide supprimé';

  // ============================================================================
  // DIALOGUE DE SUPPRESSION
  // ============================================================================

  /// Titre : confirmer suppression.
  static const String deleteConfirmTitle = 'Supprimer ce guide ?';

  /// Message : confirmer suppression avec titre et nombre d'étapes.
  static String deleteConfirmMessage(String title, int stepCount) =>
      '« $title » sera retiré de CampGuide. Ses ${stepsCount(stepCount)} seront supprimés définitivement.';

  /// Bouton : confirmer suppression.
  static const String deleteConfirmButton = 'Supprimer le guide';

  /// Champ "Mon guide" avec prénom de l'utilisateur.
  static String myGuideChip(String firstName) => 'MON GUIDE · $firstName';

  // ============================================================================
  // ÉCRAN DU NIVEAU À BULLE
  // ============================================================================

  /// Surtitre de l'écran du niveau à bulle.
  static const String bubbleLevelOvertitle = 'Guides · Accéléromètre';

  /// Titre de l'écran du niveau à bulle.
  static const String bubbleLevelTitle = 'Un camp bien à plat';

  /// Label de la carte de mesure en direct.
  static const String bubbleLevelSensorLabel =
      'ACCÉLÉROMÈTRE · MESURE EN DIRECT';

  /// Label latéral.
  static const String bubbleLevelLateral = 'Latéral';

  /// Label longitudinal.
  static const String bubbleLevelLongitudinal = 'Longitudinal';

  /// Texte info de départ.
  static const String bubbleLevelInfoStart = 'Bon point de départ';
  static const String bubbleLevelInfoDesc =
      'Posez le téléphone à plat, puis vérifiez plusieurs points avant de monter la tente.';

  /// Titre de la carte du point précédent avec angle formaté.
  static String bubbleLevelPreviousPointTitle(double angle) =>
      'Point précédent · ${angle.toStringAsFixed(1).replaceAll('.', ',')}°';

  /// Statuts d'inclinaison.
  static const String bubbleLevelStatusFlat = 'Terrain plat';
  static const String bubbleLevelStatusSlight = 'Terrain légèrement incliné';
  static const String bubbleLevelStatusInclined = 'Terrain incliné';

  /// Ligne de tolérance du guide.
  static const String bubbleLevelToleranceLine =
      'Tolérance du guide : inclinaison ≤ 2°';

  /// Tags.
  static const String bubbleLevelTagAvoid = 'À éviter';
  static const String bubbleLevelTagOk = 'Bon point';

  /// Bouton : recalibrer le niveau.
  static const String bubbleLevelRecalibrate = 'Recalibrer le niveau';

  /// État d'attente : aucune lecture reçue, aucune erreur.
  static const String bubbleLevelWaiting = 'En attente du capteur';

  /// Footer : mesure en direct.
  static const String bubbleLevelFooterLive = 'Mesure en direct · accéléromètre';

  /// Footer : capteur indisponible.
  static const String bubbleLevelFooterUnavailable =
      'Capteur indisponible sur cet appareil';

  /// Mesure libre (sans guide).
  static const String bubbleLevelFreeMeasure = 'Mesure libre';
}
