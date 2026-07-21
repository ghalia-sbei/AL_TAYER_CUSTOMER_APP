class PhoneNumberUtils {
  PhoneNumberUtils._();

  static String toE164({
    required String countryCode,
    required String nationalNumber,
  }) {
    final normalizedCountryCode = countryCode.startsWith('+')
        ? countryCode
        : '+$countryCode';
    final digits = nationalNumber.replaceAll(RegExp(r'\D'), '');
    final normalizedNationalNumber = digits.replaceFirst(RegExp(r'^0+'), '');

    return '$normalizedCountryCode$normalizedNationalNumber';
  }

  static String formatForDisplay({
    required String countryCode,
    required String phoneNumber,
  }) {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return countryCode;
    }

    final buffer = StringBuffer(countryCode);
    for (var index = 0; index < digits.length; index++) {
      if (index % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }
}
