/// Flat payload for `order.driver.cancelled_retrying`.
///
/// Driver cancelled after accept; dispatch retries — order is searching again.
class OrderDriverCancelledRetryingEvent {
  const OrderDriverCancelledRetryingEvent({
    required this.orderId,
    required this.driverName,
    this.orderNumber,
  });

  final int orderId;
  final String driverName;
  final String? orderNumber;

  factory OrderDriverCancelledRetryingEvent.fromJson(
    Map<String, dynamic> json,
  ) {
    return OrderDriverCancelledRetryingEvent(
      orderId: _asInt(json['order_id']) ?? 0,
      orderNumber: json['order_number'] as String?,
      driverName: (json['driver_name'] as String?) ?? '',
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
