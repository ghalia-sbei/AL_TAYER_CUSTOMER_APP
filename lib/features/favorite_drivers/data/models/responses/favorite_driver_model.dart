class FavoriteDriverModel {
  const FavoriteDriverModel({
    required this.driverId,
    required this.fullName,
    this.avatarUrl,
    this.vehicleTypeId,
    this.vehicleType,
    this.status,
    this.statusLabel,
  });

  final int driverId;
  final String fullName;
  final String? avatarUrl;
  final int? vehicleTypeId;
  final String? vehicleType;
  final String? status;
  final String? statusLabel;

  String get vehicleLabel {
    final trimmed = vehicleType?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return 'سائق';
  }

  factory FavoriteDriverModel.fromJson(Map<String, dynamic> json) {
    return FavoriteDriverModel(
      driverId: _asInt(json['driver_id']) ?? 0,
      fullName: (json['full_name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      vehicleTypeId: _asInt(json['vehicle_type_id']),
      vehicleType: json['vehicle_type'] as String?,
      status: json['status'] as String?,
      statusLabel: json['status_label'] as String?,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
