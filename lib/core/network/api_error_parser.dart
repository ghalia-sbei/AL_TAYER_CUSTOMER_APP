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
      return humanize(message);
    }

    return null;
  }

  /// Google/maps proxy timeouts come back as raw cURL text from the backend.
  static String humanize(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('curl error 28') ||
        lower.contains('places.googleapis.com') ||
        lower.contains('routes.googleapis.com')) {
      return 'تعذر الاتصال بخدمة الخرائط. حاول مرة أخرى لاحقاً.';
    }
    return message;
  }
}
