class ReferralInfoModel {
  const ReferralInfoModel({
    required this.referralCode,
    required this.rewardAmount,
    required this.currency,
    required this.currencyLabel,
  });

  final String referralCode;
  final num rewardAmount;
  final String currency;
  final String currencyLabel;

  String get rewardAmountLabel {
    if (rewardAmount == rewardAmount.roundToDouble()) {
      return rewardAmount.toInt().toString();
    }
    return rewardAmount.toString();
  }

  factory ReferralInfoModel.fromJson(Map<String, dynamic> json) {
    return ReferralInfoModel(
      referralCode: (json['referral_code'] as String?) ?? '',
      rewardAmount: _asNum(json['reward_amount']) ?? 0,
      currency: (json['currency'] as String?) ?? '',
      currencyLabel: (json['currency_label'] as String?) ?? '',
    );
  }

  static num? _asNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }
}
