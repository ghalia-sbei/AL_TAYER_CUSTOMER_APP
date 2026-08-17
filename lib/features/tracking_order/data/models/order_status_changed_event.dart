/// Flat payload for `order.status.changed` (decoded Reverb `data` field).
class OrderStatusChangedEvent {
  const OrderStatusChangedEvent({
    required this.orderId,
    required this.status,
    this.orderNumber,
    this.statusLabel,
    this.driver,
  });

  final int orderId;
  final String status;
  final String? orderNumber;
  final String? statusLabel;
  final OrderStatusDriverInfo? driver;

  factory OrderStatusChangedEvent.fromJson(Map<String, dynamic> json) {
    final driverRaw = json['driver'];
    Map<String, dynamic>? driverMap;
    if (driverRaw is Map<String, dynamic>) {
      driverMap = driverRaw;
    } else if (driverRaw is Map) {
      driverMap = Map<String, dynamic>.from(driverRaw);
    }

    return OrderStatusChangedEvent(
      orderId: _asInt(json['order_id']) ?? 0,
      orderNumber: json['order_number'] as String?,
      status: (json['status'] as String?) ?? '',
      statusLabel: json['status_label'] as String?,
      driver: driverMap == null
          ? null
          : OrderStatusDriverInfo.fromJson(driverMap),
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

class OrderStatusDriverInfo {
  const OrderStatusDriverInfo({
    required this.fullName,
    this.driverNumber,
    this.avatarUrl,
    this.vehicleType,
    this.averageRating,
  });

  final String fullName;
  final String? driverNumber;
  final String? avatarUrl;
  final String? vehicleType;
  final double? averageRating;

  factory OrderStatusDriverInfo.fromJson(Map<String, dynamic> json) {
    final fullName = (json['full_name'] as String?)?.trim() ?? '';
    final first = (json['first_name'] as String?)?.trim() ?? '';
    final last = (json['last_name'] as String?)?.trim() ?? '';
    final composed = [first, last].where((p) => p.isNotEmpty).join(' ');
    final name = fullName.isNotEmpty
        ? fullName
        : (composed.isNotEmpty
            ? composed
            : ((json['name'] as String?)?.trim() ?? ''));

    final vehicleRaw = json['vehicle_type'];
    String? vehicleType;
    if (vehicleRaw is String) {
      vehicleType = vehicleRaw.trim();
    } else if (vehicleRaw is Map) {
      vehicleType = (vehicleRaw['name'] as String?)?.trim();
    }

    return OrderStatusDriverInfo(
      fullName: name,
      driverNumber: (json['driver_number'] as String?)?.trim() ??
          (json['phone'] as String?)?.trim(),
      avatarUrl: (json['avatar_url'] as String?)?.trim() ??
          (json['avatar'] as String?)?.trim(),
      vehicleType: vehicleType == null || vehicleType.isEmpty
          ? null
          : vehicleType,
      averageRating: _asDouble(json['average_rating']),
    );
  }

  static double? _asDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
