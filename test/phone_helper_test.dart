import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/core/constants/strings.dart';
import 'package:campsense/core/utils/phone_helper.dart';

void main() {
  group('PhoneHelper international & Tunisia tests', () {
    test('getDialCode returns expected country prefixes', () {
      expect(PhoneHelper.getDialCode('TN'), '+216');
      expect(PhoneHelper.getDialCode('FR'), '+33');
      expect(PhoneHelper.getDialCode('DZ'), '+213');
    });

    test('Tunisia custom rules require 8 digits starting with 2, 4, 5, or 9 and reject fake patterns', () {
      expect(
        PhoneHelper.validateForCountry(
          input: '22 332 751',
          countryCode: 'TN',
          countryName: 'Tunisie',
          required: true,
        ),
        isNull,
      );
      expect(
        PhoneHelper.validateForCountry(
          input: '71 234 568',
          countryCode: 'TN',
          countryName: 'Tunisie',
          required: true,
        ),
        AppStrings.errInvalidPhoneForCountry('Tunisie'),
      );
      expect(
        PhoneHelper.validateForCountry(
          input: '22222222',
          countryCode: 'TN',
          countryName: 'Tunisie',
        ),
        AppStrings.errInvalidPhonePattern,
      );
      expect(
        PhoneHelper.validateForCountry(
          input: '23456789',
          countryCode: 'TN',
          countryName: 'Tunisie',
        ),
        AppStrings.errInvalidPhonePattern,
      );
      expect(
        PhoneHelper.validateForCountry(
          input: '21212121',
          countryCode: 'TN',
          countryName: 'Tunisie',
        ),
        AppStrings.errInvalidPhonePattern,
      );
    });

    test('libphonenumber validates France and other countries via isValidNumberForRegion', () {
      expect(
        PhoneHelper.validateForCountry(
          input: '06 12 34 56 78',
          countryCode: 'FR',
          countryName: 'France',
          required: true,
        ),
        isNull,
      );
      expect(
        PhoneHelper.validateForCountry(
          input: '06 12 34',
          countryCode: 'FR',
          countryName: 'France',
          required: true,
        ),
        AppStrings.errInvalidPhoneForCountry('France'),
      );
      expect(
        PhoneHelper.validateForCountry(
          input: '06 66 66 66 66',
          countryCode: 'FR',
          countryName: 'France',
        ),
        AppStrings.errInvalidPhoneForCountry('France'),
      );
    });

    test('toE164 produces compact E.164 international format without leading 0', () {
      expect(PhoneHelper.toE164('22 332 751', 'TN'), '+21622332751');
      expect(PhoneHelper.toE164('06 12 34 56 78', 'FR'), '+33612345678');
    });

    test('detectPastedInternational detects +33 and 0033 numbers and extracts national digits', () {
      final plus33 = PhoneHelper.detectPastedInternational('+33612345678');
      expect(plus33, isNotNull);
      expect(plus33!.countryCode, 'FR');
      expect(plus33.nationalDigits, '612345678');

      final zeroZero33 = PhoneHelper.detectPastedInternational('0033612345678');
      expect(zeroZero33, isNotNull);
      expect(zeroZero33!.countryCode, 'FR');
      expect(zeroZero33.nationalDigits, '612345678');
    });

    test('formatAsYouType formats numbers according to country', () {
      expect(PhoneHelper.formatAsYouType('22332751', 'TN'), '22 332 751');
      expect(PhoneHelper.formatAsYouType('0612345678', 'FR'), '06 12 34 56 78');
    });
  });
}
