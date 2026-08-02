class SavedAddressModel {
  const SavedAddressModel({
    required this.id,
    required this.formattedAddress,
    required this.latitude,
    required this.longitude,
    this.governorateId,
    this.label,
    this.isDefault = false,
    this.createdAt,
  });

  final int id;
  final int? governorateId;
  final String? label;
  final String formattedAddress;
  final double latitude;
  final double longitude;
  final bool isDefault;
  final String? createdAt;

  String get displayTitle {
    final trimmed = label?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return formattedAddress;
  }

  factory SavedAddressModel.fromJson(Map<String, dynamic> json) {
    return SavedAddressModel(
      id: _asInt(json['id']) ?? 0,
      governorateId: _asInt(json['governorate_id'] ?? json['governorateId']),
      label: json['label'] as String?,
      formattedAddress:
          (json['formatted_address'] ?? json['formattedAddress'] ?? '')
              as String,
      latitude: _asDouble(json['latitude']) ?? 0,
      longitude: _asDouble(json['longitude']) ?? 0,
      isDefault: json['is_default'] as bool? ??
          json['isDefault'] as bool? ??
          false,
      createdAt: json['created_at'] as String? ?? json['createdAt'] as String?,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
