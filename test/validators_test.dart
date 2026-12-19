import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/core/constants/location_data.dart';
import 'package:campsense/core/constants/strings.dart';
import 'package:campsense/core/utils/validators.dart';

void main() {
  group('Validators tests', () {
    test('validateFullName requires at least 3 characters', () {
      expect(Validators.validateFullName(null), AppStrings.errNameTooShort);
      expect(Validators.validateFullName(''), AppStrings.errNameTooShort);
      expect(Validators.validateFullName('AB'), AppStrings.errNameTooShort);
      expect(Validators.validateFullName('   AB   '), AppStrings.errNameTooShort);
      expect(Validators.validateFullName('Ali'), isNull);
      expect(Validators.validateFullName('Azza Drissi'), isNull);
    });

    test('validateLocationField validates country and city', () {
      expect(Validators.validateLocationField(null), AppStrings.errFieldRequired);
      expect(Validators.validateLocationField('  '), AppStrings.errFieldRequired);
      expect(Validators.validateLocationField('A'), AppStrings.errLocationTooShort);
      expect(Validators.validateLocationField('Tunisie'), isNull);
      expect(Validators.validateLocationField('Tunis'), isNull);
    });

    test('validateEmail enforces strict email format and trims outer spaces', () {
      expect(Validators.validateEmail(null), AppStrings.errFieldRequired);
      expect(Validators.validateEmail(''), AppStrings.errFieldRequired);
      expect(Validators.validateEmail('invalid-email'), AppStrings.errInvalidEmail);
      expect(Validators.validateEmail('user@'), AppStrings.errInvalidEmail);
      expect(Validators.validateEmail('@domain.com'), AppStrings.errInvalidEmail);
      expect(Validators.validateEmail('user@domain'), AppStrings.errInvalidEmail);
      expect(Validators.validateEmail('user@domain.c'), AppStrings.errInvalidEmail);
      expect(Validators.validateEmail('user name@domain.tn'), AppStrings.errEmailSpaces);
      expect(Validators.validateEmail('  azza.drissi@example.com  '), isNull);
      expect(Validators.validateEmail('camper123@sub.domain.tn'), isNull);
    });

    test('validatePassword requires at least 8 chars with letter and number', () {
      expect(Validators.validatePassword(null), AppStrings.errFieldRequired);
      expect(Validators.validatePassword(''), AppStrings.errFieldRequired);
      expect(Validators.validatePassword('short7'), AppStrings.errPasswordTooShort);
      expect(Validators.validatePassword('allcharacterswithoutdigits'), AppStrings.errPasswordTooShort);
      expect(Validators.validatePassword('1234567890'), AppStrings.errPasswordTooShort);
      expect(Validators.validatePassword('Camp1234'), isNull);
      expect(Validators.validatePassword('securePass99!'), isNull);
    });

    test('validateConfirmPassword ensures password match', () {
      expect(Validators.validateConfirmPassword(null, 'Pass1234'), AppStrings.errFieldRequired);
      expect(Validators.validateConfirmPassword('', 'Pass1234'), AppStrings.errFieldRequired);
      expect(Validators.validateConfirmPassword('Different1234', 'Pass1234'), AppStrings.errPasswordsDoNotMatch);
      expect(Validators.validateConfirmPassword('Pass1234', 'Pass1234'), isNull);
    });

    test('validatePhone enforces Tunisian 8-digit rules and rejects fake patterns', () {
      // Optional vs required
      expect(Validators.validatePhone(null), isNull);
      expect(Validators.validatePhone(''), isNull);
      expect(Validators.validatePhone('   '), isNull);
      expect(Validators.validatePhone('', required: true), AppStrings.errFieldRequired);

      // Valid Tunisian numbers (mobile 2/4/5/9, landline 7) with spaces/hyphens/+216/00216
      expect(Validators.validatePhone('22 332 751', required: true), isNull);
      expect(Validators.validatePhone('+216 22 332 751'), isNull);
      expect(Validators.validatePhone('00216-55-412-980'), isNull);
      expect(Validators.validatePhone('71 234 568'), isNull);
      expect(Validators.validatePhone('98 112 345'), isNull);
      expect(Validators.validatePhone('40 512 890'), isNull);

      // Invalid length, characters, or prefix
      expect(Validators.validatePhone('123'), AppStrings.errInvalidPhone);
      expect(Validators.validatePhone('223344556'), AppStrings.errInvalidPhone);
      expect(Validators.validatePhone('22 33A 751'), AppStrings.errInvalidPhone);
      expect(Validators.validatePhone('12 345 679'), AppStrings.errInvalidPhone);
      expect(Validators.validatePhone('06 00 00 00 27'), AppStrings.errInvalidPhone);

      // Rejected patterns: identical, sequences, repeated pairs
      expect(Validators.validatePhone('22222222'), AppStrings.errInvalidPhonePattern);
      expect(Validators.validatePhone('99999999'), AppStrings.errInvalidPhonePattern);
      expect(Validators.validatePhone('23456789'), AppStrings.errInvalidPhonePattern);
      expect(Validators.validatePhone('98765432'), AppStrings.errInvalidPhonePattern);
      expect(Validators.validatePhone('21212121'), AppStrings.errInvalidPhonePattern);
      expect(Validators.validatePhone('98989898'), AppStrings.errInvalidPhonePattern);
      expect(Validators.validatePhone('23452345'), AppStrings.errInvalidPhonePattern);
    });

    test('validateAdultBirthDate enforces 18+ years old', () {
      final refDate = DateTime(2026, 12, 19);

      expect(Validators.validateAdultBirthDate(null, now: refDate), AppStrings.errFieldRequired);
      // 17 years old (turns 18 tomorrow)
      expect(
        Validators.validateAdultBirthDate(DateTime(2008, 12, 20), now: refDate),
        AppStrings.errUnder18,
      );
      // Exactly 18 today
      expect(
        Validators.validateAdultBirthDate(DateTime(2008, 12, 19), now: refDate),
        isNull,
      );
      // 25 years old
      expect(
        Validators.validateAdultBirthDate(DateTime(2001, 5, 10), now: refDate),
        isNull,
      );
      // Future date
      expect(
        Validators.validateAdultBirthDate(DateTime(2027, 1, 1), now: refDate),
        AppStrings.errUnder18,
      );
    });

    test('evaluatePasswordStrength rates complexity properly', () {
      expect(Validators.evaluatePasswordStrength('short'), PasswordStrength.weak);
      expect(Validators.evaluatePasswordStrength('password1'), PasswordStrength.medium);
      expect(Validators.evaluatePasswordStrength('Str0ngP@ssw0rd!'), PasswordStrength.strong);
    });

    test('maskPhoneNumber masks all except last 2 digits', () {
      expect(Validators.maskPhoneNumber(null), '');
      expect(Validators.maskPhoneNumber(''), '');
      expect(Validators.maskPhoneNumber('22 332 751'), '•• •• •• 51');
      expect(Validators.maskPhoneNumber('12'), '12');
    });

    test('LocationData search ignores case and accents and validates 24 governorates', () {
      expect(LocationData.tunisianGovernorates.length, 24);
      final tMatches = LocationData.searchGovernorates('t');
      expect(tMatches.any((g) => g.name == 'Tunis'), isTrue);
      expect(tMatches.any((g) => g.name == 'Tozeur'), isTrue);
      expect(tMatches.any((g) => g.name == 'Tataouine'), isTrue);

      expect(LocationData.findGovernorateByExactName('beja')?.name, 'Béja');
      expect(LocationData.findGovernorateByExactName('tunis')?.id, 'TN-11');
      expect(LocationData.findGovernorateByExactName('Tuni'), isNull);
      expect(LocationData.findGovernorateByExactName('soussa'), isNull);

      final countryMatches = LocationData.searchCountries('etats');
      expect(countryMatches.any((c) => c.code == 'US'), isTrue);
    });

    test('validateGovernorateOrRegion enforces Tunisia & organizer rules', () {
      // Tunisia: rejects partial/unknown text
      expect(
        Validators.validateGovernorateOrRegion(
          countryCode: 'TN',
          role: 'camper',
          governorateId: null,
          typedGovernorateText: 'Tuni',
        ),
        AppStrings.errInvalidGovernorate,
      );
      expect(
        Validators.validateGovernorateOrRegion(
          countryCode: 'TN',
          role: 'camper',
          governorateId: null,
          typedGovernorateText: 'soussa',
        ),
        AppStrings.errInvalidGovernorate,
      );
      // Tunisia: valid ID
      expect(
        Validators.validateGovernorateOrRegion(
          countryCode: 'TN',
          role: 'camper',
          governorateId: 'TN-11',
          typedGovernorateText: 'Tunis',
        ),
        isNull,
      );
      // Non-Tunisia: optional for camper, required for organizer
      expect(
        Validators.validateGovernorateOrRegion(
          countryCode: 'FR',
          role: 'camper',
          regionText: '',
        ),
        isNull,
      );
      expect(
        Validators.validateGovernorateOrRegion(
          countryCode: 'FR',
          role: 'organizer',
          regionText: '',
        ),
        AppStrings.errFieldRequired,
      );
    });

    test('validateCity enforces 2..100 chars, rejects digits/symbols-only and scripts', () {
      expect(Validators.validateCity(null), AppStrings.errFieldRequired);
      expect(Validators.validateCity('  '), AppStrings.errFieldRequired);
      expect(Validators.validateCity('A'), AppStrings.errCityLength);
      expect(Validators.validateCity('12345'), AppStrings.errCityOnlyDigitsOrSymbols);
      expect(Validators.validateCity('---!!'), AppStrings.errCityOnlyDigitsOrSymbols);
      expect(Validators.validateCity('<script>alert(1)</script>'), AppStrings.errDangerousCharacters);
      expect(Validators.validateCity('La Marsa'), isNull);
      expect(Validators.validateCity('  Béja  '), isNull);
    });
  });
}
