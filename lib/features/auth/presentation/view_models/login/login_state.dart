enum LoginStatus { initial, loading, success, failure }

class LoginState {
  const LoginState({
    this.status = LoginStatus.initial,
    this.identifier = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.errorMessage,
  });

  final LoginStatus status;
  final String identifier;
  final String password;
  final bool isPasswordVisible;
  final String? errorMessage;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    String? identifier,
    String? password,
    bool? isPasswordVisible,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      identifier: identifier ?? this.identifier,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
