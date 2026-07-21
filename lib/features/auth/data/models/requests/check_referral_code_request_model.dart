class CheckReferralCodeRequestModel {
  const CheckReferralCodeRequestModel({required this.referralCode});

  final String referralCode;

  Map<String, dynamic> toJson() => {
    'referral_code': referralCode,
  };
}
