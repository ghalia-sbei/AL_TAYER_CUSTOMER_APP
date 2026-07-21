class ApiErrorParser {
  ApiErrorParser._();

  static String? extractMessage(dynamic data) {
    if (data is! Map<String, dynamic>) {
      return null;
    }

    final errors = data['errors'];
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

    final message = data['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }

    return null;
  }
}
