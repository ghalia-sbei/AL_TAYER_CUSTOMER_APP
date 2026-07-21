enum ChangePhoneStatus { initial, loading, success, failure }

class ChangePhoneState {
  const ChangePhoneState({
    this.status = ChangePhoneStatus.initial,
    this.countryCode = '+963',
    this.phoneNumber = '',
    this.errorMessage,
  });

  final ChangePhoneStatus status;
  final String countryCode;
  final String phoneNumber;
  final String? errorMessage;

  bool get isLoading => status == ChangePhoneStatus.loading;

  ChangePhoneState copyWith({
    ChangePhoneStatus? status,
    String? countryCode,
    String? phoneNumber,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChangePhoneState(
      status: status ?? this.status,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
