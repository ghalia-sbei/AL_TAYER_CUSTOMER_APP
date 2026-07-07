enum ForgetPasswordStatus { initial, loading, success, failure }

class ForgetPasswordState {
  const ForgetPasswordState({
    this.status = ForgetPasswordStatus.initial,
    this.phoneNumber = '',
    this.countryCode = '+963',
    this.errorMessage,
  });

  final ForgetPasswordStatus status;
  final String phoneNumber;
  final String countryCode;
  final String? errorMessage;

  bool get isLoading => status == ForgetPasswordStatus.loading;

  ForgetPasswordState copyWith({
    ForgetPasswordStatus? status,
    String? phoneNumber,
    String? countryCode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ForgetPasswordState(
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
