import '../constants/location_data.dart';
import '../constants/strings.dart';

enum PasswordStrength {
  weak,
  medium,
  strong,
}

/// Form input validators for CampSense with French localized error messages.
class Validators {
  Validators._();

  /// Validates full name: must have at least 3 characters.
  static String? validateFullName(String? value) {
    if (value == null || value.trim().length < 3) {
      return AppStrings.errNameTooShort;
    }
    return null;
  }

  /// Validates required short text fields like country or city.
  static String? validateLocationField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.errFieldRequired;
    }
    if (value.trim().length < 2) {
      return AppStrings.errLocationTooShort;
    }
    return null;
  }

  /// Checks whether text contains dangerous HTML/script characters.
  static bool hasDangerousCharacters(String value) {
    if (value.contains('<') || value.contains('>')) return true;
    final lower = value.toLowerCase();
    return lower.contains('<script') ||
        lower.contains('</script') ||
        lower.contains('javascript:') ||
        lower.contains('onerror=') ||
        lower.contains('onload=');
  }

  /// Validates country by its ISO code against [LocationData.countries].
  static String? validateCountryCode(String? code) {
    if (code == null || code.trim().isEmpty) {
      return AppStrings.errFieldRequired;
    }
    if (LocationData.findCountryByCode(code) == null) {
      return AppStrings.errInvalidCountry;
    }
    return null;
  }

  /// Validates Tunisian governorate selection or free-text region for other countries.
  /// Required for all Tunisian users and for all organizers.
  static String? validateGovernorateOrRegion({
    required String? countryCode,
    required String role,
    String? governorateId,
    String? typedGovernorateText,
    String? regionText,
  }) {
    final isTunisia = countryCode == LocationData.defaultCountryCode;
    final isOrganizer = role == 'organizer';

    if (isTunisia) {
      final rawTyped = typedGovernorateText?.trim() ?? '';
      if (governorateId != null &&
          LocationData.findGovernorateById(governorateId) != null) {
        return null;
      }
      if (rawTyped.isEmpty) {
        return AppStrings.errFieldRequired;
      }
      // Reject partial or unknown text
      if (LocationData.findGovernorateByExactName(rawTyped) == null) {
        return AppStrings.errInvalidGovernorate;
      }
      return null;
    } else {
      final trimmedRegion = regionText?.trim() ?? '';
      if (trimmedRegion.isEmpty) {
        return isOrganizer ? AppStrings.errFieldRequired : null;
      }
      if (hasDangerousCharacters(trimmedRegion)) {
        return AppStrings.errDangerousCharacters;
      }
      return null;
    }
  }

  /// Validates free-text city field:
  /// - Required, trimmed, 2..100 characters
  /// - Must contain at least one letter (not only digits/symbols)
  /// - Must not contain dangerous characters (<, >, script)
  static String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.errFieldRequired;
    }
    final trimmed = value.trim();
    if (hasDangerousCharacters(trimmed)) {
      return AppStrings.errDangerousCharacters;
    }
    if (trimmed.length < 2 || trimmed.length > 100) {
      return AppStrings.errCityLength;
    }
    // Must contain at least one letter (including accented letters)
    if (!RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]').hasMatch(trimmed)) {
      return AppStrings.errCityOnlyDigitsOrSymbols;
    }
    return null;
  }

  /// Validates years of camping experience (0..80).
  static String? validateYearsExperience(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.errFieldRequired;
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 0 || parsed > 80) {
      return AppStrings.errInvalidYearsExp;
    }
    return null;
  }

  /// Validates organizer presentation (min 20 characters, no dangerous script tags).
  static String? validatePresentation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.errFieldRequired;
    }
    final trimmed = value.trim();
    if (hasDangerousCharacters(trimmed)) {
      return AppStrings.errDangerousCharacters;
    }
    if (trimmed.length < 20) {
      return AppStrings.errPresentationTooShort;
    }
    return null;
  }

  /// Validates optional Facebook or Instagram profile/page URL.
  static String? validateSocialLink(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional
    }
    final trimmed = value.trim();
    if (hasDangerousCharacters(trimmed)) {
      return AppStrings.errDangerousCharacters;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return AppStrings.errInvalidSocialLink;
    }
    final host = uri.host.toLowerCase();
    final isAllowedHost = host.contains('facebook.com') ||
        host.contains('fb.com') ||
        host.contains('instagram.com') ||
        host.contains('instagr.am');
    if (!isAllowedHost) {
      return AppStrings.errInvalidSocialLink;
    }
    return null;
  }

  /// Validates email address format:
  /// - Trims leading/trailing spaces
  /// - Rejects internal spaces
  /// - Exactly one '@' with non-empty local and domain parts
  /// - Domain contains at least one '.' and a final extension of >= 2 letters
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.errFieldRequired;
    }

    final trimmed = value.trim();
    if (RegExp(r'\s').hasMatch(trimmed)) {
      return AppStrings.errEmailSpaces;
    }

    final parts = trimmed.split('@');
    if (parts.length != 2) {
      return AppStrings.errInvalidEmail;
    }

    final local = parts[0];
    final domain = parts[1];
    if (local.isEmpty || domain.isEmpty || !domain.contains('.')) {
      return AppStrings.errInvalidEmail;
    }

    final domainLabels = domain.split('.');
    if (domainLabels.any((label) => label.isEmpty)) {
      return AppStrings.errInvalidEmail;
    }

    final tld = domainLabels.last;
    if (!RegExp(r'^[A-Za-z]{2,}$').hasMatch(tld)) {
      return AppStrings.errInvalidEmail;
    }

    final validEmail = RegExp(
      r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
    );
    if (!validEmail.hasMatch(trimmed)) {
      return AppStrings.errInvalidEmail;
    }

    return null;
  }

  /// Validates password: at least 8 chars, with at least 1 letter and 1 number.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.errFieldRequired;
    }
    final hasMinLength = value.length >= 8;
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
    final hasDigit = RegExp(r'[0-9]').hasMatch(value);

    if (!hasMinLength || !hasLetter || !hasDigit) {
      return AppStrings.errPasswordTooShort;
    }
    return null;
  }

  /// Validates password confirmation.
  static String? validateConfirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return AppStrings.errFieldRequired;
    }
    if (value != originalPassword) {
      return AppStrings.errPasswordsDoNotMatch;
    }
    return null;
  }

  /// Cleans a Tunisian phone number:
  /// - Removes spaces and hyphens
  /// - Strips leading +216 or 00216 prefix if present
  static String cleanTunisianPhone(String raw) {
    var cleaned = raw.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (cleaned.startsWith('+216')) {
      cleaned = cleaned.substring(4);
    } else if (cleaned.startsWith('00216')) {
      cleaned = cleaned.substring(5);
    }
    return cleaned;
  }

  /// Validates Tunisian phone numbers (8 digits: mobile 2/4/5/9 or landline 7):
  /// - Cleans spaces, hyphens, and +216 / 00216 prefix
  /// - Digits only, exact length 8
  /// - Starts with 2, 4, 5, 7, or 9
  /// - Rejects identical digits (00000000, 11111111...)
  /// - Rejects obvious sequences (12345678, 87654321, ...)
  /// - Rejects repeated patterns (12121212, 98989898, 12341234...)
  static String? validatePhone(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? AppStrings.errFieldRequired : null;
    }

    final cleaned = cleanTunisianPhone(value);

    // Digits only and exact length 8
    if (!RegExp(r'^[0-9]{8}$').hasMatch(cleaned)) {
      return AppStrings.errInvalidPhone;
    }

    // Valid Tunisian prefixes: 2, 4, 5, 9 (mobile) or 7 (landline)
    if (!RegExp(r'^[24579]').hasMatch(cleaned)) {
      return AppStrings.errInvalidPhone;
    }

    // Reject all identical digits (e.g. 22222222, 99999999)
    if (RegExp(r'^(\d)\1{7}$').hasMatch(cleaned)) {
      return AppStrings.errInvalidPhonePattern;
    }

    // Reject repeated 2-digit or 4-digit patterns (e.g. 21212121, 98989898, 20202020, 23452345)
    if (RegExp(r'^(\d{2})\1{3}$').hasMatch(cleaned) ||
        RegExp(r'^(\d{4})\1$').hasMatch(cleaned)) {
      return AppStrings.errInvalidPhonePattern;
    }

    // Reject ascending or descending consecutive sequences (e.g. 23456789, 98765432)
    if (_isConsecutiveSequence(cleaned)) {
      return AppStrings.errInvalidPhonePattern;
    }

    return null;
  }

  static bool _isConsecutiveSequence(String digits) {
    var ascending = true;
    var descending = true;
    for (var i = 1; i < digits.length; i++) {
      final prev = digits.codeUnitAt(i - 1);
      final curr = digits.codeUnitAt(i);
      if (curr - prev != 1) ascending = false;
      if (prev - curr != 1) descending = false;
    }
    return ascending || descending;
  }

  /// Validates that the user is at least 18 years old.
  static String? validateAdultBirthDate(DateTime? birthDate, {DateTime? now}) {
    if (birthDate == null) {
      return AppStrings.errFieldRequired;
    }

    final today = now ?? DateTime.now();
    if (birthDate.isAfter(today)) {
      return AppStrings.errUnder18;
    }

    var age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }

    if (age < 18) {
      return AppStrings.errUnder18;
    }
    return null;
  }

  /// Calculates password strength: Weak, Medium, Strong.
  static PasswordStrength evaluatePasswordStrength(String password) {
    if (password.length < 8) return PasswordStrength.weak;

    var score = 0;
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;

    if (score < 3) {
      return PasswordStrength.weak;
    } else if (score < 5) {
      return PasswordStrength.medium;
    } else {
      return PasswordStrength.strong;
    }
  }

  /// Formats phone number for display with security mask: e.g. "•• •• •• 27"
  static String maskPhoneNumber(String? phone) {
    if (phone == null || phone.trim().isEmpty) {
      return '';
    }
    final clean = phone.trim();
    if (clean.length <= 2) return clean;
    final last2 = clean.substring(clean.length - 2);
    return '•• •• •• $last2';
  }
}
