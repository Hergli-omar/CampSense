import 'package:dlibphonenumber/dlibphonenumber.dart';
import '../constants/location_data.dart';
import '../constants/strings.dart';

/// Result of parsing a pasted international phone number.
class ParsedInternationalPhone {
  final String countryCode;
  final String nationalDigits;

  const ParsedInternationalPhone({
    required this.countryCode,
    required this.nationalDigits,
  });
}

/// Phone formatting, parsing, and validation helper powered by `dlibphonenumber`
/// plus custom strict rules for Tunisia (+216).
class PhoneHelper {
  PhoneHelper._();

  static final PhoneNumberUtil _util = PhoneNumberUtil.instance;

  /// Returns the international dial code (e.g. "+216", "+33") for an ISO region.
  static String getDialCode(String countryCode) {
    final code = _util.getCountryCodeForRegion(countryCode.toUpperCase());
    return code > 0 ? '+$code' : '';
  }

  /// Formats digits as the user types using Google's `AsYouTypeFormatter`.
  static String formatAsYouType(String rawDigits, String countryCode) {
    final digits = rawDigits.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';

    final formatter = _util.getAsYouTypeFormatter(countryCode.toUpperCase());
    formatter.clear();
    var formatted = '';
    for (var i = 0; i < digits.length; i++) {
      formatted = formatter.inputDigit(digits[i]);
    }
    return formatted;
  }

  /// Detects if the user pasted a full international number (+33... or 0033...).
  /// Returns the detected ISO country code and national digits, or null if not international.
  static ParsedInternationalPhone? detectPastedInternational(String rawInput) {
    final compact = rawInput.trim().replaceAll(RegExp(r'[\s\-().]'), '');
    String? international;
    if (compact.startsWith('+')) {
      international = compact;
    } else if (compact.startsWith('00') && compact.length > 4) {
      international = '+${compact.substring(2)}';
    }
    if (international == null) return null;

    try {
      final parsed = _util.parse(international, 'ZZ');
      final region = _util.getRegionCodeForNumber(parsed);
      if (region == null ||
          region == 'ZZ' ||
          LocationData.findCountryByCode(region) == null) {
        return null;
      }
      return ParsedInternationalPhone(
        countryCode: region,
        nationalDigits: parsed.nationalNumber.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Extracts ISO country code and formatted national text from a stored E.164 phone.
  static ParsedInternationalPhone? parseStoredE164(
    String? storedPhone, {
    String fallbackCountryCode = LocationData.defaultCountryCode,
  }) {
    if (storedPhone == null || storedPhone.trim().isEmpty) return null;
    final trimmed = storedPhone.trim();
    try {
      final parsed = _util.parse(trimmed, fallbackCountryCode);
      final region = _util.getRegionCodeForNumber(parsed) ?? fallbackCountryCode;
      final national = parsed.nationalNumber.toString();
      return ParsedInternationalPhone(
        countryCode: region,
        nationalDigits: formatAsYouType(national, region),
      );
    } catch (_) {
      return ParsedInternationalPhone(
        countryCode: fallbackCountryCode,
        nationalDigits: trimmed.replaceAll(RegExp(r'\D'), ''),
      );
    }
  }

  /// Converts a valid national input + ISO country code into E.164 format
  /// (e.g. "+21622123456", "+33612345678" without leading 0 or spaces).
  static String? toE164(String? input, String countryCode) {
    if (input == null || input.trim().isEmpty) return null;
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;

    final iso = countryCode.toUpperCase();
    if (iso == 'TN') {
      final cleanTn = digits.startsWith('216') && digits.length > 8
          ? digits.substring(3)
          : digits;
      return '+216$cleanTn';
    }

    try {
      final parsed = _util.parse(digits, iso);
      return _util.format(parsed, PhoneNumberFormat.e164);
    } catch (_) {
      final dial = getDialCode(iso);
      return '$dial$digits';
    }
  }

  /// Validates a phone number for [countryCode].
  /// - Tunisia ('TN'): custom 8-digit rule (starts with 2, 4, 5, or 9) + anti-fake patterns.
  /// - Other countries: `PhoneNumberUtil.isValidNumberForRegion` + anti-fake patterns.
  static String? validateForCountry({
    required String? input,
    required String countryCode,
    required String countryName,
    bool required = false,
  }) {
    if (input == null || input.trim().isEmpty) {
      return required ? AppStrings.errFieldRequired : null;
    }

    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return required ? AppStrings.errFieldRequired : null;
    }

    final iso = countryCode.toUpperCase();
    if (iso == 'TN') {
      if (!RegExp(r'^[2459][0-9]{7}$').hasMatch(digits)) {
        return AppStrings.errInvalidPhoneForCountry(countryName);
      }
      if (_isFakeNumberPattern(digits)) {
        return AppStrings.errInvalidPhonePattern;
      }
      return null;
    }

    try {
      final parsed = _util.parse(digits, iso);
      if (!_util.isValidNumberForRegion(parsed, iso)) {
        return AppStrings.errInvalidPhoneForCountry(countryName);
      }
      final nationalDigits = parsed.nationalNumber.toString();
      if (_isFakeNumberPattern(nationalDigits)) {
        return AppStrings.errInvalidPhonePattern;
      }
      return null;
    } catch (_) {
      return AppStrings.errInvalidPhoneForCountry(countryName);
    }
  }

  static bool _isFakeNumberPattern(String digits) {
    if (digits.length < 6) return false;
    // All identical digits (e.g. 22222222)
    if (RegExp(r'^(\d)\1+$').hasMatch(digits)) {
      return true;
    }
    // Repeated 2-digit pattern (e.g. 12121212, 98989898)
    if (digits.length >= 6 &&
        digits.length.isEven &&
        RegExp(r'^(\d{2})\1+$').hasMatch(digits)) {
      return true;
    }
    // Obvious ascending or descending sequences (e.g. 12345678, 87654321)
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
}
