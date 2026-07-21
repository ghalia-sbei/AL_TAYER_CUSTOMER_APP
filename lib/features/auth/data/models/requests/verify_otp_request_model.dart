class VerifyOtpRequestModel {
  const VerifyOtpRequestModel({
    required this.phoneNumber,
    required this.otp,
  });

  final String phoneNumber;
  final String otp;

  Map<String, dynamic> toJson() => {
    'phone_number': phoneNumber,
    'otp': otp,
  };
}
