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
  bool get isPercentage => discountType == 'percentage';
  bool get isFixed => discountType == 'fixed';

  factory NotificationCouponModel.fromJson(Map<String, dynamic> json) {
    return NotificationCouponModel(
      id: _asInt(json['id']) ?? 0,
      code: _asString(json['code']),
      discountType: _asString(json['discount_type']),
      discountTypeLabel: _asString(json['discount_type_label']),
      discountValue: _asDiscountValue(json['discount_value']),
      endDate: _asString(json['end_date']),
    );
  }
}

class NotificationPayloadModel {
  const NotificationPayloadModel({
    required this.type,
    required this.nextScreen,
    this.orderId,
    this.applicationId,
    this.raw = const {},
  });

  final String type;
  final String nextScreen;
  final int? orderId;
  final int? applicationId;
  final Map<String, dynamic> raw;

  bool get isEmpty =>
      type.isEmpty &&
      nextScreen.isEmpty &&
      orderId == null &&
      applicationId == null;

  factory NotificationPayloadModel.fromJson(Map<String, dynamic> json) {
    return NotificationPayloadModel(
      type: _asString(json['type']),
      nextScreen: _asString(json['next_screen']),
      orderId: _asInt(json['order_id']),
      applicationId: _asInt(json['application_id']),
      raw: Map<String, dynamic>.from(json),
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
  bool get isSystem => type == 'system';
  bool get isNormal => type == 'normal';
  bool get isNormalOrSystem => isNormal || isSystem;
  bool get hasCoupon => coupon != null && !coupon!.isEmpty;

  String get dateLabel {
    if (isPromotion && coupon != null && coupon!.endDate.trim().isNotEmpty) {
      return 'ينتهي بـ ${_dateOnly(coupon!.endDate)}';
    }
    return _dateOnly(sentAt.isNotEmpty ? sentAt : createdAt);
  }

  String get discountCode => coupon?.code ?? '';

  String get discountRateLabel {
    final c = coupon;
    if (c == null || c.isEmpty) return '';

    final value = c.discountValue.trim();
    if (c.isPercentage) {
      final normalized =
          value.endsWith('.00') ? value.substring(0, value.length - 3) : value;
      return 'نسبة الخصم: $normalized%';
    }
    if (c.isFixed) {
      return 'قيمة الخصم: $value';
    }
    return 'الخصم: $value';
  }

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    final couponRaw = json['coupon'];
    final dataRaw = json['data'];
    return NotificationItemModel(
      id: _asInt(json['id']) ?? 0,
      title: _asString(json['title']),
      body: _asString(json['body']),
      type: _asString(json['type']),
      typeLabel: _asString(json['type_label']),
      isRead: _asBool(json['is_read']),
      readAt: _asNullableString(json['read_at']),
      sentAt: _asString(json['sent_at']),
      createdAt: _asString(json['created_at']),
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

  NotificationItemModel copyWith({
    bool? isRead,
    String? readAt,
    NotificationCouponModel? coupon,
    NotificationPayloadModel? payload,
    bool clearCoupon = false,
    bool clearPayload = false,
  }) {
    return NotificationItemModel(
      id: id,
      title: title,
      body: body,
      type: type,
      typeLabel: typeLabel,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      sentAt: sentAt,
      createdAt: createdAt,
      coupon: clearCoupon ? null : coupon ?? this.coupon,
      payload: clearPayload ? null : payload ?? this.payload,
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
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

String _asString(dynamic value) {
  if (value == null) return '';
  if (value is String) return value;
  return value.toString();
}

String? _asNullableString(dynamic value) {
  if (value == null) return null;
  final text = _asString(value).trim();
  return text.isEmpty ? null : text;
}

String _asDiscountValue(dynamic value) {
  if (value == null) return '';
  if (value is String) return value.trim();
  if (value is int) return value.toString();
  if (value is num) {
    final asDouble = value.toDouble();
    if (asDouble == asDouble.roundToDouble()) {
      return asDouble.toInt().toString();
    }
    return asDouble.toString();
  }
  return value.toString();
}

String _dateOnly(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  return trimmed.split(' ').take(3).join(' ');
}
