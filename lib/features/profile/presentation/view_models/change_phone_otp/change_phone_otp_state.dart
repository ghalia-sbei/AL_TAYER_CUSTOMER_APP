enum ChangePhoneOtpStatus { initial, loading, success, failure }

class ChangePhoneOtpState {
  static const int resendCooldownSeconds = 60;

  const ChangePhoneOtpState({
    this.status = ChangePhoneOtpStatus.initial,
    this.phoneNumber = '',
    this.otp = '',
    this.resendSecondsRemaining = resendCooldownSeconds,
    this.otpResetVersion = 0,
    this.errorMessage,
  });

  final ChangePhoneOtpStatus status;
  final String phoneNumber;
  final String otp;
  final int resendSecondsRemaining;
  final int otpResetVersion;
  final String? errorMessage;

  bool get isLoading => status == ChangePhoneOtpStatus.loading;
  bool get canResend => resendSecondsRemaining <= 0;

  ChangePhoneOtpState copyWith({
    ChangePhoneOtpStatus? status,
    String? phoneNumber,
    String? otp,
    int? resendSecondsRemaining,
    int? otpResetVersion,
    String? errorMessage,
    bool clearError = false,
    bool clearOtp = false,
  }) {
    return ChangePhoneOtpState(
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otp: clearOtp ? '' : (otp ?? this.otp),
      resendSecondsRemaining:
          resendSecondsRemaining ?? this.resendSecondsRemaining,
      otpResetVersion: otpResetVersion ?? this.otpResetVersion,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
