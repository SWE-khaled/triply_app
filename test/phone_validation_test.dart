import 'package:flutter_test/flutter_test.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:triply/core/utils/phone_validation.dart';

void main() {
  Country country(String iso) =>
      phoneCountries.firstWhere((country) => country.code == iso);

  test('Egypt requires 11 digits including the leading zero', () {
    final egypt = country('EG');
    expect(validatePhone(phoneNumberFor(egypt, '01123456789'), egypt), isNull);
    expect(
      validatePhone(phoneNumberFor(egypt, '1123456789'), egypt),
      isNotNull,
    );
  });

  test('Egypt leading zero is stripped before saving', () {
    expect(
      normalizePhone(country: country('EG'), nationalNumber: '01123456789'),
      '+201123456789',
    );
  });

  test('saved Egyptian phone is displayed in local 11-digit form', () {
    expect(nationalNumberForField('+201012345678'), '01012345678');
    expect(countryForPhone('+201012345678').code, 'EG');
  });

  test('every fixed-length country in the table accepts only its length', () {
    const lengths = <String, int>{
      'EG': 11,
      'SA': 9,
      'AE': 9,
      'KW': 8,
      'QA': 8,
      'BH': 8,
      'OM': 8,
      'JO': 9,
      'IQ': 10,
      'LB': 8,
      'MA': 9,
      'DZ': 10,
      'TN': 8,
      'LY': 9,
      'SD': 9,
      'YE': 9,
      'TR': 10,
      'US': 10,
      'CA': 10,
      'GB': 10,
      'FR': 9,
      'IN': 10,
      'PK': 10,
      'CN': 11,
      'JP': 10,
      'AU': 9,
    };
    for (final entry in lengths.entries) {
      final selected = country(entry.key);
      final valid = entry.key == 'EG'
          ? '01${'1' * (entry.value - 2)}'
          : '5' * entry.value;
      expect(
        validatePhone(phoneNumberFor(selected, valid), selected),
        isNull,
        reason: '${entry.key} should accept ${entry.value} digits',
      );
      expect(
        validatePhone(
          phoneNumberFor(selected, '5' * (entry.value - 1)),
          selected,
        ),
        isNotNull,
        reason: '${entry.key} should reject ${entry.value - 1} digits',
      );
      expect(
        validatePhone(
          phoneNumberFor(selected, '5' * (entry.value + 1)),
          selected,
        ),
        isNotNull,
        reason: '${entry.key} should reject ${entry.value + 1} digits',
      );
    }
  });

  test('Germany accepts 9-13 digits and Italy 9-11 with the +39 code', () {
    final germany = country('DE');
    final italy = country('IT');

    expect(italy.dialCode, '39');
    expect(fullCodeFor(italy), '39');
    expect(validatePhone(phoneNumberFor(germany, '5' * 9), germany), isNull);
    expect(validatePhone(phoneNumberFor(germany, '5' * 13), germany), isNull);
    expect(
      validatePhone(phoneNumberFor(germany, '5' * 14), germany),
      isNotNull,
    );
    expect(validatePhone(phoneNumberFor(italy, '5' * 9), italy), isNull);
    expect(validatePhone(phoneNumberFor(italy, '5' * 11), italy), isNull);
    expect(validatePhone(phoneNumberFor(italy, '5' * 12), italy), isNotNull);
    expect(
      normalizePhone(country: italy, nationalNumber: '3331234567'),
      '+393331234567',
    );
  });

  test('shared +1 is read as US while Canada still validates 10 digits', () {
    expect(countryForPhone('+14155552671').code, 'US');
    final canada = country('CA');
    expect(validatePhone(phoneNumberFor(canada, '5' * 10), canada), isNull);
    expect(validatePhone(phoneNumberFor(canada, '5' * 9), canada), isNotNull);
  });

  test('countries outside the table keep their package min/max lengths', () {
    final switzerland = country('CH');
    final packageCountry = phoneCountries.firstWhere((c) => c.code == 'CH');

    expect(ruleFor(switzerland).minLength, packageCountry.minLength);
    expect(ruleFor(switzerland).maxLength, packageCountry.maxLength);
    expect(
      validatePhone(
        phoneNumberFor(switzerland, '5' * packageCountry.minLength),
        switzerland,
      ),
      isNull,
    );
  });

  test('hint follows the selected country', () {
    expect(phoneHintFor(country('EG')), '01XXXXXXXXX');
    expect(phoneHintFor(country('SA')), 'XXXXXXXXX');
    expect(phoneHintFor(country('KW')), 'XXXXXXXX');
    expect(phoneHintFor(country('DE')), '9–13 digits');
    expect(phoneHintFor(country('IT')), '9–11 digits');
  });

  test('guide phone fields are Egypt only and mandatory', () {
    expect(guidePhoneCountries, hasLength(1));
    expect(guidePhoneCountries.single.code, 'EG');
    expect(guidePhoneCountry().code, 'EG');

    final egypt = guidePhoneCountry();
    expect(
      validatePhone(phoneNumberFor(egypt, ''), egypt),
      'Enter your phone number',
    );
    expect(
      validatePhone(phoneNumberFor(egypt, '0112345678'), egypt),
      isNotNull,
    );
    expect(validatePhone(phoneNumberFor(egypt, '01123456789'), egypt), isNull);
  });

  test('guide display drops non-Egyptian saved numbers', () {
    expect(guideNationalNumberForField('+201012345678'), '01012345678');
    expect(guideNationalNumberForField('00201012345678'), '01012345678');
    expect(guideNationalNumberForField('+4915112345678'), '');
    expect(guideNationalNumberForField(null), '');
    expect(normalizeGuidePhone('01012345678'), '+201012345678');
  });
}
