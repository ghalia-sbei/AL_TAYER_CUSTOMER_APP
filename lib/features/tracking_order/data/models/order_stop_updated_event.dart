/// Flat payload for `order.stop.updated` (decoded Reverb `data` field).
class OrderStopUpdatedEvent {
  const OrderStopUpdatedEvent({
    required this.orderId,
    required this.stopId,
    required this.sequenceNumber,
    required this.stopType,
    required this.status,
    this.stopTypeLabel,
    this.formattedAddress,
    this.arrivedAt,
    this.completedAt,
  });

  final int orderId;
  final int stopId;
  final int sequenceNumber;
  final String stopType;
  final String status;
  final String? stopTypeLabel;
  final String? formattedAddress;
  final String? arrivedAt;
  final String? completedAt;

  bool get isPickup => stopType == 'pickup';
  bool get isDropoff => stopType == 'dropoff';
  bool get isArrived => status == 'arrived';
  bool get isCompleted => status == 'completed';

  factory OrderStopUpdatedEvent.fromJson(Map<String, dynamic> json) {
    return OrderStopUpdatedEvent(
      orderId: _asInt(json['order_id']) ?? 0,
      stopId: _asInt(json['stop_id']) ?? 0,
      sequenceNumber: _asInt(json['sequence_number']) ?? 0,
      stopType: (json['stop_type'] as String?) ?? '',
      stopTypeLabel: json['stop_type_label'] as String?,
      formattedAddress: json['formatted_address'] as String?,
      status: (json['status'] as String?) ?? '',
      arrivedAt: json['arrived_at'] as String?,
      completedAt: json['completed_at'] as String?,
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
