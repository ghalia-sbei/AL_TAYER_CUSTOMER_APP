class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/auth/login';
  static const String signUp = '/auth/sign-up';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String completeSignUp = '/auth/complete-sign-up';
  static const String createPassword = '/auth/create-password';
  static const String forgetPassword = '/auth/forget-password';
  static const String forgetPasswordVerifyOtp = '/auth/forget-password/verify-otp';
  static const String forgetPasswordResendOtp = '/auth/forget-password/resend-otp';
  static const String resetPassword = '/auth/reset-password';
}
