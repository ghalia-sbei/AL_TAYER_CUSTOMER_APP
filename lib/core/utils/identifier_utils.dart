class IdentifierUtils {
  IdentifierUtils._();

  static bool isEmail(String value) => value.contains('@');

  static bool isPhone(String value) => !isEmail(value);

  static String? phoneFromIdentifier(String identifier) {
    final trimmed = identifier.trim();
    if (trimmed.isEmpty || isEmail(trimmed)) {
      return null;
    }
    return trimmed;
  }

  static String? emailFromIdentifier(String identifier) {
    final trimmed = identifier.trim();
    if (trimmed.isEmpty || !isEmail(trimmed)) {
      return null;
    }
    return trimmed;
  }
}
