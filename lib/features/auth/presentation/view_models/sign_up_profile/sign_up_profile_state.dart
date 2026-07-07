enum SignUpProfileStatus { initial, loading, success, failure }

class SignUpProfileState {
  const SignUpProfileState({
    this.status = SignUpProfileStatus.initial,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.inviteCode = '',
    this.profileImagePath,
    this.errorMessage,
  });

  final SignUpProfileStatus status;
  final String firstName;
  final String lastName;
  final String email;
  final String inviteCode;
  final String? profileImagePath;
  final String? errorMessage;

  bool get isLoading => status == SignUpProfileStatus.loading;

  SignUpProfileState copyWith({
    SignUpProfileStatus? status,
    String? firstName,
    String? lastName,
    String? email,
    String? inviteCode,
    String? profileImagePath,
    String? errorMessage,
    bool clearError = false,
    bool clearProfileImage = false,
  }) {
    return SignUpProfileState(
      status: status ?? this.status,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      inviteCode: inviteCode ?? this.inviteCode,
      profileImagePath: clearProfileImage
          ? null
          : profileImagePath ?? this.profileImagePath,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
