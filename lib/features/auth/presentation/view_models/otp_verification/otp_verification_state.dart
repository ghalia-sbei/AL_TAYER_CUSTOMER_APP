enum OtpVerificationStatus { initial, loading, success, failure }

class OtpVerificationState {
  static const int resendCooldownSeconds = 60;

  const OtpVerificationState({
    this.status = OtpVerificationStatus.initial,
    this.countryCode = '+963',
    this.phoneNumber = '',
    this.otp = '',
    this.resendSecondsRemaining = resendCooldownSeconds,
    this.otpResetVersion = 0,
    this.errorMessage,
  });

  final OtpVerificationStatus status;
  final String countryCode;
  final String phoneNumber;
  final String otp;
  final int resendSecondsRemaining;
  final int otpResetVersion;
  final String? errorMessage;

  bool get isLoading => status == OtpVerificationStatus.loading;
  bool get canResend => resendSecondsRemaining <= 0;
  bool get isOtpComplete => otp.trim().length == 6;

  OtpVerificationState copyWith({
    OtpVerificationStatus? status,
    String? countryCode,
    String? phoneNumber,
    String? otp,
    int? resendSecondsRemaining,
    int? otpResetVersion,
    String? errorMessage,
    bool clearError = false,
    bool clearOtp = false,
  }) {
    return OtpVerificationState(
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
