enum ForgetPasswordOtpStatus { initial, loading, success, failure }

class ForgetPasswordOtpState {
  static const int resendCooldownSeconds = 60;

  const ForgetPasswordOtpState({
    this.status = ForgetPasswordOtpStatus.initial,
    this.countryCode = '+963',
    this.phoneNumber = '',
    this.otp = '',
    this.resendSecondsRemaining = resendCooldownSeconds,
    this.otpResetVersion = 0,
    this.errorMessage,
  });

  final ForgetPasswordOtpStatus status;
  final String countryCode;
  final String phoneNumber;
  final String otp;
  final int resendSecondsRemaining;
  final int otpResetVersion;
  final String? errorMessage;

  bool get isLoading => status == ForgetPasswordOtpStatus.loading;
  bool get canResend => resendSecondsRemaining <= 0;

  ForgetPasswordOtpState copyWith({
    ForgetPasswordOtpStatus? status,
    String? countryCode,
    String? phoneNumber,
    String? otp,
    int? resendSecondsRemaining,
    int? otpResetVersion,
    String? errorMessage,
    bool clearError = false,
    bool clearOtp = false,
  }) {
    return ForgetPasswordOtpState(
      status: status ?? this.status,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otp: clearOtp ? '' : (otp ?? this.otp),
      resendSecondsRemaining:
          resendSecondsRemaining ?? this.resendSecondsRemaining,
      otpResetVersion: otpResetVersion ?? this.otpResetVersion,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
