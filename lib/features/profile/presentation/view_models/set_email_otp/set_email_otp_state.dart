enum SetEmailOtpStatus { initial, loading, success, failure }

class SetEmailOtpState {
  static const int resendCooldownSeconds = 60;

  const SetEmailOtpState({
    this.status = SetEmailOtpStatus.initial,
    this.email = '',
    this.otp = '',
    this.resendSecondsRemaining = resendCooldownSeconds,
    this.otpResetVersion = 0,
    this.errorMessage,
  });

  final SetEmailOtpStatus status;
  final String email;
  final String otp;
  final int resendSecondsRemaining;
  final int otpResetVersion;
  final String? errorMessage;

  bool get isLoading => status == SetEmailOtpStatus.loading;
  bool get canResend => resendSecondsRemaining <= 0;

  SetEmailOtpState copyWith({
    SetEmailOtpStatus? status,
    String? email,
    String? otp,
    int? resendSecondsRemaining,
    int? otpResetVersion,
    String? errorMessage,
    bool clearError = false,
    bool clearOtp = false,
  }) {
    return SetEmailOtpState(
      status: status ?? this.status,
      email: email ?? this.email,
      otp: clearOtp ? '' : (otp ?? this.otp),
      resendSecondsRemaining:
          resendSecondsRemaining ?? this.resendSecondsRemaining,
      otpResetVersion: otpResetVersion ?? this.otpResetVersion,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
