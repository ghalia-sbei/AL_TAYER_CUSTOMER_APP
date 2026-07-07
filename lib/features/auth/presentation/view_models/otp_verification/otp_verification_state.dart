enum OtpVerificationStatus { initial, loading, success, failure }

class OtpVerificationState {
  const OtpVerificationState({
    this.status = OtpVerificationStatus.initial,
    this.countryCode = '+963',
    this.phoneNumber = '',
    this.otp = '',
    this.resendSecondsRemaining = 30,
    this.errorMessage,
  });

  final OtpVerificationStatus status;
  final String countryCode;
  final String phoneNumber;
  final String otp;
  final int resendSecondsRemaining;
  final String? errorMessage;

  bool get isLoading => status == OtpVerificationStatus.loading;
  bool get canResend => resendSecondsRemaining <= 0;

  OtpVerificationState copyWith({
    OtpVerificationStatus? status,
    String? countryCode,
    String? phoneNumber,
    String? otp,
    int? resendSecondsRemaining,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OtpVerificationState(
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
