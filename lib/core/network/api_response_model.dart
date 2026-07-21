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

    return ApiResponseModel<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: rawData == null
          ? null
          : fromJsonT != null && rawData is Map<String, dynamic>
          ? fromJsonT(rawData)
          : null,
    );
  }
}
