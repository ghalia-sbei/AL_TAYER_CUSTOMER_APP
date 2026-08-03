class ApiErrorParser {
  ApiErrorParser._();

  static String? extractMessage(dynamic data) {
    if (data is! Map) {
      return null;
    }

    final map = Map<String, dynamic>.from(data);
    final errors = map['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
    }

    final message = map['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }

    return null;
  }
}
