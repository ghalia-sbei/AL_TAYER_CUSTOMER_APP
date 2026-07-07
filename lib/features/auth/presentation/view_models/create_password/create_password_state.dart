enum CreatePasswordStatus { initial, loading, success, failure }

class CreatePasswordState {
  const CreatePasswordState({
    this.status = CreatePasswordStatus.initial,
    this.password = '',
    this.confirmPassword = '',
    this.isPasswordVisible = false,
    this.isConfirmPasswordVisible = false,
    this.errorMessage,
  });

  final CreatePasswordStatus status;
  final String password;
  final String confirmPassword;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final String? errorMessage;

  bool get isLoading => status == CreatePasswordStatus.loading;

  CreatePasswordState copyWith({
    CreatePasswordStatus? status,
    String? password,
    String? confirmPassword,
    bool? isPasswordVisible,
    bool? isConfirmPasswordVisible,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CreatePasswordState(
      status: status ?? this.status,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      isConfirmPasswordVisible:
          isConfirmPasswordVisible ?? this.isConfirmPasswordVisible,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
