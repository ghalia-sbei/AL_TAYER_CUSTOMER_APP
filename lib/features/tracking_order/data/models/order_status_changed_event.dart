/// Flat payload for `order.status.changed` (decoded Reverb `data` field).
class OrderStatusChangedEvent {
  const OrderStatusChangedEvent({
    required this.orderId,
    required this.status,
    this.orderNumber,
    this.statusLabel,
  });

  final int orderId;
  final String status;
  final String? orderNumber;
  final String? statusLabel;

  factory OrderStatusChangedEvent.fromJson(Map<String, dynamic> json) {
    return OrderStatusChangedEvent(
      orderId: _asInt(json['order_id']) ?? 0,
      orderNumber: json['order_number'] as String?,
      status: (json['status'] as String?) ?? '',
      statusLabel: json['status_label'] as String?,
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
