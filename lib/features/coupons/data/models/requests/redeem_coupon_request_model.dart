class RedeemCouponRequestModel {
  const RedeemCouponRequestModel({required this.code});

  final String code;

  Map<String, dynamic> toJson() => {'code': code};
}
