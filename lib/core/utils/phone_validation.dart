import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';

/// Dial code and accepted national length(s) for a country.
typedef PhoneRule = ({String dialCode, int minLength, int maxLength});

/// The lengths requested by the product, keyed by ISO code (not dial code:
/// +1 is shared by the US and Canada). Egypt is typed with a leading zero,
/// Germany/Italy accept a range; every other entry is a fixed length.
const Map<String, PhoneRule> kPhoneRules = <String, PhoneRule>{
  'EG': (dialCode: '20', minLength: 11, maxLength: 11),
  'SA': (dialCode: '966', minLength: 9, maxLength: 9),
  'AE': (dialCode: '971', minLength: 9, maxLength: 9),
  'KW': (dialCode: '965', minLength: 8, maxLength: 8),
  'QA': (dialCode: '974', minLength: 8, maxLength: 8),
  'BH': (dialCode: '973', minLength: 8, maxLength: 8),
  'OM': (dialCode: '968', minLength: 8, maxLength: 8),
  'JO': (dialCode: '962', minLength: 9, maxLength: 9),
  'IQ': (dialCode: '964', minLength: 10, maxLength: 10),
  'LB': (dialCode: '961', minLength: 8, maxLength: 8),
  'MA': (dialCode: '212', minLength: 9, maxLength: 9),
  'DZ': (dialCode: '213', minLength: 10, maxLength: 10),
  'TN': (dialCode: '216', minLength: 8, maxLength: 8),
  'LY': (dialCode: '218', minLength: 9, maxLength: 9),
  'SD': (dialCode: '249', minLength: 9, maxLength: 9),
  'YE': (dialCode: '967', minLength: 9, maxLength: 9),
  'TR': (dialCode: '90', minLength: 10, maxLength: 10),
  'US': (dialCode: '1', minLength: 10, maxLength: 10),
  'CA': (dialCode: '1', minLength: 10, maxLength: 10),
  'GB': (dialCode: '44', minLength: 10, maxLength: 10),
  'DE': (dialCode: '49', minLength: 9, maxLength: 13),
  'FR': (dialCode: '33', minLength: 9, maxLength: 9),
  // intl_phone_field 3.2.0 ships Italy as +41/13; override it here.
  'IT': (dialCode: '39', minLength: 9, maxLength: 11),
  'IN': (dialCode: '91', minLength: 10, maxLength: 10),
  'PK': (dialCode: '92', minLength: 10, maxLength: 10),
  'CN': (dialCode: '86', minLength: 11, maxLength: 11),
  'JP': (dialCode: '81', minLength: 10, maxLength: 10),
  'AU': (dialCode: '61', minLength: 9, maxLength: 9),
};

/// Package countries with the product rules applied, so the picker itself
/// shows the corrected dial code and lengths (notably Italy +39).
final List<Country> phoneCountries = List<Country>.unmodifiable(
  countries.map((country) {
    final rule = kPhoneRules[country.code];
    if (rule == null) return country;
    return Country(
      name: country.name,
      nameTranslations: country.nameTranslations,
      flag: country.flag,
      code: country.code,
      dialCode: rule.dialCode,
      minLength: rule.minLength,
      maxLength: rule.maxLength,
    );
  }),
);

Country defaultPhoneCountry() =>
    phoneCountries.firstWhere((country) => country.code == 'EG');

PhoneRule ruleFor(Country country) =>
    kPhoneRules[country.code] ??
    (
      dialCode: country.dialCode,
      minLength: country.minLength,
      maxLength: country.maxLength,
    );

/// Full international code to display/save for [country].
String fullCodeFor(Country country) => kPhoneRules.containsKey(country.code)
    ? ruleFor(country).dialCode
    : country.fullCountryCode;

int phoneMinLength(Country country) => ruleFor(country).minLength;

int phoneMaxLength(Country country) => ruleFor(country).maxLength;

final List<({String code, String iso})> _dialEntries = () {
  final entries = <({String code, String iso, int priority})>[
    ...kPhoneRules.entries
        .where((entry) => entry.key != 'CA')
        .map(
          (entry) => (code: entry.value.dialCode, iso: entry.key, priority: 1),
        ),
    ...phoneCountries
        .where((country) => !kPhoneRules.containsKey(country.code))
        .map(
          (country) =>
              (code: country.fullCountryCode, iso: country.code, priority: 0),
        ),
  ];
  entries.sort(
    (a, b) => b.code.length.compareTo(a.code.length) != 0
        ? b.code.length.compareTo(a.code.length)
        : b.priority.compareTo(a.priority),
  );
  return List<({String code, String iso})>.unmodifiable(
    entries.map((entry) => (code: entry.code, iso: entry.iso)),
  );
}();

Country? _countryByIso(String iso) {
  for (final country in phoneCountries) {
    if (country.code == iso) return country;
  }
  return null;
}

/// Builds the selected country from a saved complete number such as
/// `+201012345678`. Falls back to Egypt when the value is missing/invalid.
Country countryForPhone(String? completeNumber) {
  if (completeNumber == null || completeNumber.trim().isEmpty) {
    return defaultPhoneCountry();
  }
  final digits = completeNumber
      .trim()
      .replaceFirst(RegExp(r'^\+'), '')
      .replaceAll(RegExp(r'\s'), '');
  for (final entry in _dialEntries) {
    if (digits.startsWith(entry.code)) {
      return _countryByIso(entry.iso) ?? defaultPhoneCountry();
    }
  }
  return defaultPhoneCountry();
}

/// Extracts the national digits shown inside the phone field (the dial code
/// lives in the country button). For Egypt the leading zero is re-added so an
/// already-saved `+2010...` is shown as `010...` and passes the 11-digit rule.
String nationalNumberForField(String? savedPhone) {
  if (savedPhone == null || savedPhone.trim().isEmpty) return '';
  final country = countryForPhone(savedPhone);
  final digits = savedPhone
      .trim()
      .replaceFirst(RegExp(r'^\+'), '')
      .replaceAll(RegExp(r'\s'), '');
  final code = fullCodeFor(country);
  if (!digits.startsWith(code)) return '';
  final national = digits.substring(code.length);
  if (country.code == 'EG' && !national.startsWith('0')) {
    return '0$national';
  }
  return national;
}

/// Converts a national number into the value persisted in Firestore/Paymob.
/// Egypt's typed leading zero is removed so `01123456789` becomes
/// `+201123456789` instead of `+2001123456789`.
String normalizePhone({
  required Country country,
  required String nationalNumber,
}) {
  final digits = nationalNumber.trim().replaceAll(RegExp(r'\D'), '');
  final normalized = country.code == 'EG' && digits.startsWith('0')
      ? digits.substring(1)
      : digits;
  return '+${fullCodeFor(country)}$normalized';
}

/// Builds a [PhoneNumber] for the custom validator when only raw text is
/// available (for example right after the user changes country).
PhoneNumber phoneNumberFor(Country country, String nationalNumber) {
  return PhoneNumber(
    countryISOCode: country.code,
    countryCode: '+${fullCodeFor(country)}',
    number: nationalNumber,
  );
}

/// Placeholder that follows the selected country. Egypt keeps the local
/// `01...` form; variable lengths show their range instead of fake digits.
String phoneHintFor(Country country) {
  if (country.code == 'EG') return '01XXXXXXXXX';
  final rule = ruleFor(country);
  if (rule.minLength != rule.maxLength) {
    return '${rule.minLength}–${rule.maxLength} digits';
  }
  return List.filled(rule.minLength, 'X').join();
}

/// Returns an error message, or `null` when the number is valid for [country].
String? validatePhone(PhoneNumber? phone, Country country) {
  final number = (phone?.number ?? '').trim();
  if (number.isEmpty) return 'Enter your phone number';
  if (!RegExp(r'^\d+$').hasMatch(number)) return 'Enter digits only';

  if (country.code == 'EG') {
    if (number.length != 11 || !number.startsWith('0')) {
      return 'Enter 11 digits starting with 0 (e.g. 01XXXXXXXXX)';
    }
    final mobile = number.substring(1);
    if (!RegExp(r'^1[0125]\d{8}$').hasMatch(mobile)) {
      return 'Enter a valid Egyptian mobile';
    }
    return null;
  }

  final rule = ruleFor(country);
  if (number.length < rule.minLength || number.length > rule.maxLength) {
    if (rule.minLength == rule.maxLength) {
      return 'Enter ${rule.minLength} digits for ${country.name}';
    }
    return 'Enter ${rule.minLength}–${rule.maxLength} digits for ${country.name}';
  }
  return null;
}

// ───────── Guide-only helpers ─────────
// The tourist flow keeps the full country list; the guide flow is locked to
// Egypt, so it uses these instead of the generic helpers above.

/// Only Egypt is offered in any Tour Guide phone field.
final List<Country> guidePhoneCountries = List<Country>.unmodifiable([
  defaultPhoneCountry(),
]);

/// Guide phone fields never change country, even when an old saved number
/// came from another country.
Country guidePhoneCountry() => defaultPhoneCountry();

/// Egyptian numbers are shown without `+20` and with the leading `0` restored.
/// A legacy non-Egyptian number is dropped so the guide must enter an Egyptian
/// number instead of silently keeping an invalid one.
String guideNationalNumberForField(String? savedPhone) {
  if (savedPhone == null || savedPhone.trim().isEmpty) return '';
  final digits = savedPhone.trim().replaceAll(RegExp(r'\s'), '');
  final withoutPlus = digits.startsWith('+') ? digits.substring(1) : digits;
  final code = fullCodeFor(defaultPhoneCountry());
  final national = withoutPlus.startsWith(code)
      ? withoutPlus.substring(code.length)
      : withoutPlus.startsWith('00$code')
      ? withoutPlus.substring(4)
      : '';
  if (national.isEmpty) return '';
  return national.startsWith('0') ? national : '0$national';
}

/// Persists the guide's Egyptian number as `+20...`.
String normalizeGuidePhone(String nationalNumber) => normalizePhone(
  country: defaultPhoneCountry(),
  nationalNumber: nationalNumber,
);
