enum SetEmailStatus { initial, loading, success, failure }

class SetEmailState {
  const SetEmailState({
    this.status = SetEmailStatus.initial,
    this.email = '',
    this.errorMessage,
  });

  final SetEmailStatus status;
  final String email;
  final String? errorMessage;

  bool get isLoading => status == SetEmailStatus.loading;

  SetEmailState copyWith({
    SetEmailStatus? status,
    String? email,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SetEmailState(
      status: status ?? this.status,
      email: email ?? this.email,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
