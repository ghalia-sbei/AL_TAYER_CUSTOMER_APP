class NotificationCouponModel {
  const NotificationCouponModel({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountTypeLabel,
    required this.discountValue,
    required this.endDate,
  });

  final int id;
  final String code;
  final String discountType;
  final String discountTypeLabel;
  final String discountValue;
  final String endDate;

  bool get isEmpty => code.isEmpty;

  factory NotificationCouponModel.fromJson(Map<String, dynamic> json) {
    return NotificationCouponModel(
      id: _asInt(json['id']) ?? 0,
      code: (json['code'] as String?) ?? '',
      discountType: (json['discount_type'] as String?) ?? '',
      discountTypeLabel: (json['discount_type_label'] as String?) ?? '',
      discountValue: (json['discount_value'] as String?) ?? '',
      endDate: (json['end_date'] as String?) ?? '',
    );
  }
}

class NotificationPayloadModel {
  const NotificationPayloadModel({
    required this.type,
    required this.nextScreen,
    required this.orderId,
  });

  final String type;
  final String nextScreen;
  final int? orderId;

  bool get isEmpty => type.isEmpty && nextScreen.isEmpty && orderId == null;

  factory NotificationPayloadModel.fromJson(Map<String, dynamic> json) {
    return NotificationPayloadModel(
      type: (json['type'] as String?) ?? '',
      nextScreen: (json['next_screen'] as String?) ?? '',
      orderId: _asInt(json['order_id']),
    );
  }
}

class NotificationItemModel {
  const NotificationItemModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.typeLabel,
    required this.isRead,
    required this.readAt,
    required this.sentAt,
    required this.createdAt,
    this.coupon,
    this.payload,
  });

  final int id;
  final String title;
  final String body;
  final String type;
  final String typeLabel;
  final bool isRead;
  final String? readAt;
  final String sentAt;
  final String createdAt;
  final NotificationCouponModel? coupon;
  final NotificationPayloadModel? payload;

  bool get isPromotion => type == 'promotion';

  String get dateLabel {
    if (isPromotion && coupon != null && coupon!.endDate.trim().isNotEmpty) {
      return 'ينتهي بـ ${_dateOnly(coupon!.endDate)}';
    }
    return _dateOnly(sentAt);
  }

  String get discountCode => coupon?.code ?? '';

  String get discountRateLabel {
    final c = coupon;
    if (c == null || c.isEmpty) return '';

    final value = c.discountValue.trim();
    if (c.discountType == 'percentage') {
      final normalized = value.endsWith('.00') ? value.substring(0, value.length - 3) : value;
      return 'نسبة الخصم: $normalized%';
    }
    return 'نسبة الخصم: ثابت ($value)';
  }

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    final couponRaw = json['coupon'];
    final dataRaw = json['data'];
    return NotificationItemModel(
      id: _asInt(json['id']) ?? 0,
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
      typeLabel: (json['type_label'] as String?) ?? '',
      isRead: _asBool(json['is_read']),
      readAt: json['read_at'] as String?,
      sentAt: (json['sent_at'] as String?) ?? '',
      createdAt: (json['created_at'] as String?) ?? '',
      coupon: couponRaw is Map<String, dynamic>
          ? NotificationCouponModel.fromJson(couponRaw)
          : (couponRaw is Map
                ? NotificationCouponModel.fromJson(
                    Map<String, dynamic>.from(couponRaw),
                  )
                : null),
      payload: dataRaw is Map<String, dynamic>
          ? NotificationPayloadModel.fromJson(dataRaw)
          : (dataRaw is Map
                ? NotificationPayloadModel.fromJson(
                    Map<String, dynamic>.from(dataRaw),
                  )
                : null),
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final v = value.trim().toLowerCase();
    return v == 'true' || v == '1';
  }
  return false;
}

String _dateOnly(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  return trimmed.split(' ').take(3).join(' ');
}
