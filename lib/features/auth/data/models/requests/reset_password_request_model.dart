class ResetPasswordRequestModel {
  const ResetPasswordRequestModel({
    required this.resetToken,
    required this.password,
    required this.passwordConfirmation,
  });

  final String resetToken;
  final String password;
  final String passwordConfirmation;

  Map<String, dynamic> toJson() => {
        'reset_token': resetToken,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
}
