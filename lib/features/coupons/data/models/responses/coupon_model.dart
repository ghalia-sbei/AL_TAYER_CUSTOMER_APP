enum CouponDiscountType { fixed, percentage }

class CouponModel {
  const CouponModel({
    required this.couponUsageId,
    required this.code,
    required this.discountType,
    required this.discountTypeLabel,
    required this.discountValue,
    this.maxDiscountAmount,
    this.expiresAt,
    this.redeemedAt,
    this.isExpired = false,
  });

  final int couponUsageId;
  final String code;
  final CouponDiscountType discountType;
  final String discountTypeLabel;
  final String discountValue;
  final String? maxDiscountAmount;
  final String? expiresAt;
  final String? redeemedAt;
  final bool isExpired;

  bool get isFixed => discountType == CouponDiscountType.fixed;
  bool get isPercentage => discountType == CouponDiscountType.percentage;

  String get discountDisplay {
    final formatted = _formatAmount(discountValue);
    if (isPercentage) return '$formatted%';
    return formatted;
  }

  String get discountUnitLabel => isPercentage ? 'خصم' : 'ل.س';

  String get expiryDateLabel {
    final raw = expiresAt?.trim();
    if (raw == null || raw.isEmpty) return '';

    final datePart = raw.split(' ').first;
    final parts = datePart.split('-');
    if (parts.length == 3) {
      final year = parts[0];
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (month != null && day != null) {
        return '$day/$month/$year';
      }
    }
    return raw;
  }

  factory CouponModel.fromJson(
    Map<String, dynamic> json, {
    bool isExpired = false,
  }) {
    final typeRaw = (json['discount_type'] as String?)?.toLowerCase() ?? '';
    final discountType = typeRaw == 'fixed'
        ? CouponDiscountType.fixed
        : CouponDiscountType.percentage;

    return CouponModel(
      couponUsageId: _asInt(json['coupon_usage_id']) ?? 0,
      code: (json['code'] as String?) ?? '',
      discountType: discountType,
      discountTypeLabel: (json['discount_type_label'] as String?) ?? '',
      discountValue: (json['discount_value'] as String?) ?? '0',
      maxDiscountAmount: json['max_discount_amount'] as String?,
      expiresAt: json['expires_at'] as String?,
      redeemedAt: json['redeemed_at'] as String?,
      isExpired: isExpired,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _formatAmount(String raw) {
    final value = double.tryParse(raw);
    if (value == null) return raw;
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}

class CouponsListModel {
  const CouponsListModel({
    this.active = const [],
    this.expired = const [],
  });

  final List<CouponModel> active;
  final List<CouponModel> expired;

  factory CouponsListModel.fromJson(Map<String, dynamic> json) {
    return CouponsListModel(
      active: _parseList(json['active'], isExpired: false),
      expired: _parseList(json['expired'], isExpired: true),
    );
  }

  static List<CouponModel> _parseList(dynamic raw, {required bool isExpired}) {
    if (raw is! List) return const [];
    final items = <CouponModel>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        items.add(CouponModel.fromJson(item, isExpired: isExpired));
      } else if (item is Map) {
        items.add(
          CouponModel.fromJson(
            Map<String, dynamic>.from(item),
            isExpired: isExpired,
          ),
        );
      }
    }
    return items;
  }
}
