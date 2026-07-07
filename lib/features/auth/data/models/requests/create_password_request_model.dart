class CreatePasswordRequestModel {
  const CreatePasswordRequestModel({
    required this.password,
    required this.confirmPassword,
  });

  final String password;
  final String confirmPassword;

  Map<String, dynamic> toJson() => {
        'password': password,
        'confirm_password': confirmPassword,
      };
}
