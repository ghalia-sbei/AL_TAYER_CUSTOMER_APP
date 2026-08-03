class ApiResponseModel<T> {
  const ApiResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final T? data;

  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json, {
    T Function(Map<String, dynamic> json)? fromJsonT,
  }) {
    final rawData = json['data'];
    T? parsedData;

    if (rawData != null && fromJsonT != null && rawData is Map) {
      parsedData = fromJsonT(Map<String, dynamic>.from(rawData));
    }

    return ApiResponseModel<T>(
      success: _parseSuccess(json['success']),
      message: json['message'] as String? ?? '',
      data: parsedData,
    );
  }

  static bool _parseSuccess(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1';
    }
    return false;
  }
}
