import '../models/guide_step.dart';
import '../tutorial_strings.dart';

/// Validateurs purs pour le module Guides.
///
/// Toutes les fonctions retournent [String?] : `null` si la valeur est
/// valide, un message d'erreur français sinon.
class GuideValidators {
  GuideValidators._();

  /// Valide le titre d'un guide (requis, max 80 caractères).
  static String? title(String? value) {
    if (value == null || value.trim().isEmpty) {
      return TutorialStrings.errorRequired;
    }
    if (value.trim().length > 80) {
      return TutorialStrings.errorTitleTooLong;
    }
    return null;
  }

  /// Valide la durée en minutes (requise, entier entre 1 et 600).
  static String? durationMinutes(String? value) {
    if (value == null || value.trim().isEmpty) {
      return TutorialStrings.errorRequired;
    }
    final intValue = int.tryParse(value.trim());
    if (intValue == null) {
      return TutorialStrings.errorDurationInvalid;
    }
    if (intValue < 1 || intValue > 600) {
      return TutorialStrings.errorDurationRange;
    }
    return null;
  }

  /// Valide le titre d'une étape (requis, max 80 caractères).
  static String? stepTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return TutorialStrings.errorRequired;
    }
    if (value.trim().length > 80) {
      return TutorialStrings.errorStepTitleTooLong;
    }
    return null;
  }

  /// Valide le contenu d'une étape (requis, max 600 caractères).
  static String? stepContent(String? value) {
    if (value == null || value.trim().isEmpty) {
      return TutorialStrings.errorRequired;
    }
    if (value.trim().length > 600) {
      return TutorialStrings.errorStepContentTooLong;
    }
    return null;
  }

  /// Valide la liste des étapes (au moins une requise).
  static String? stepsList(List<GuideStep> steps) {
    if (steps.isEmpty) {
      return TutorialStrings.errorStepsRequired;
    }
    return null;
  }
}
