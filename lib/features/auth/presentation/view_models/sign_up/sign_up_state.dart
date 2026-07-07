enum SignUpStatus { initial, loading, success, failure }

class SignUpState {
  const SignUpState({
    this.status = SignUpStatus.initial,
    this.phoneNumber = '',
    this.countryCode = '+963',
    this.termsAccepted = false,
    this.errorMessage,
  });

  final SignUpStatus status;
  final String phoneNumber;
  final String countryCode;
  final bool termsAccepted;
  final String? errorMessage;

  bool get isLoading => status == SignUpStatus.loading;

  SignUpState copyWith({
    SignUpStatus? status,
    String? phoneNumber,
    String? countryCode,
    bool? termsAccepted,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SignUpState(
      status: status ?? this.status,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
