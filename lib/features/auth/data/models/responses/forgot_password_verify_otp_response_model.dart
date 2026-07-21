class ForgotPasswordVerifyOtpResponseModel {
  const ForgotPasswordVerifyOtpResponseModel({required this.resetToken});

  final String resetToken;

  factory ForgotPasswordVerifyOtpResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ForgotPasswordVerifyOtpResponseModel(
      resetToken: json['reset_token'] as String? ?? '',
    );
  }
}
