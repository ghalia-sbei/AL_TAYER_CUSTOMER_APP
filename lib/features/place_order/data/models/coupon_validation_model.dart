class CouponValidationModel {
  const CouponValidationModel({
    required this.couponId,
    required this.code,
    required this.discountAmount,
  });

  final int couponId;
  final String code;
  final double discountAmount;

  String get discountLabel => '${_format(discountAmount)} ل.س';

  factory CouponValidationModel.fromJson(Map<String, dynamic> json) {
    return CouponValidationModel(
      couponId: _asInt(json['coupon_id']) ?? 0,
      code: (json['code'] as String?) ?? '',
      discountAmount: _asDouble(json['discount_amount']) ?? 0,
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

  static String _format(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}
