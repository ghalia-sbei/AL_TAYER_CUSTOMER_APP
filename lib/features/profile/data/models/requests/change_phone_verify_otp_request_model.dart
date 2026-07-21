class ChangePhoneVerifyOtpRequestModel {
  const ChangePhoneVerifyOtpRequestModel({
    required this.newPhoneNumber,
    required this.otp,
  });

  final String newPhoneNumber;
  final String otp;

  Map<String, dynamic> toJson() => {
        'new_phone_number': newPhoneNumber,
        'otp': otp,
      };
}
