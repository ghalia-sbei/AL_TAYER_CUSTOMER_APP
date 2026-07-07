enum ForgetPasswordOtpStatus { initial, loading, success, failure }

class ForgetPasswordOtpState {
  const ForgetPasswordOtpState({
    this.status = ForgetPasswordOtpStatus.initial,
    this.countryCode = '+963',
    this.phoneNumber = '',
    this.otp = '',
    this.resendSecondsRemaining = 30,
    this.errorMessage,
  });

  final ForgetPasswordOtpStatus status;
  final String countryCode;
  final String phoneNumber;
  final String otp;
  final int resendSecondsRemaining;
  final String? errorMessage;

  bool get isLoading => status == ForgetPasswordOtpStatus.loading;
  bool get canResend => resendSecondsRemaining <= 0;

  ForgetPasswordOtpState copyWith({
    ForgetPasswordOtpStatus? status,
    String? countryCode,
    String? phoneNumber,
    String? otp,
    int? resendSecondsRemaining,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ForgetPasswordOtpState(
      status: status ?? this.status,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otp: otp ?? this.otp,
      resendSecondsRemaining:
          resendSecondsRemaining ?? this.resendSecondsRemaining,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
