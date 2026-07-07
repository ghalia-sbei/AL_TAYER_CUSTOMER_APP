class VerifyOtpRequestModel {
  const VerifyOtpRequestModel({
    required this.countryCode,
    required this.phoneNumber,
    required this.otp,
  });

  final String countryCode;
  final String phoneNumber;
  final String otp;

  Map<String, dynamic> toJson() => {
        'country_code': countryCode,
        'phone_number': phoneNumber,
        'otp': otp,
      };
}
