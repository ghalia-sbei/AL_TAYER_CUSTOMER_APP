class DriverLocationUpdatedEvent {
  const DriverLocationUpdatedEvent({
    required this.driverId,
    required this.orderId,
    required this.latitude,
    required this.longitude,
    this.updatedAt,
  });

  final int driverId;
  final int orderId;
  final double latitude;
  final double longitude;
  final String? updatedAt;

  factory DriverLocationUpdatedEvent.fromJson(Map<String, dynamic> json) {
    return DriverLocationUpdatedEvent(
      driverId: _asInt(json['driver_id']) ?? 0,
      orderId: _asInt(json['order_id']) ?? 0,
      latitude: _asDouble(json['latitude']) ?? 0,
      longitude: _asDouble(json['longitude']) ?? 0,
      updatedAt: json['updated_at'] as String?,
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _asDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
