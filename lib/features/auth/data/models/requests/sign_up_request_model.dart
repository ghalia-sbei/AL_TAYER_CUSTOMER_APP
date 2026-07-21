class SignUpRequestModel {
  const SignUpRequestModel({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.deviceUid,
    required this.password,
    required this.passwordConfirmation,
    required this.platform,
    this.deviceName,
    this.fcmToken,
    this.avatarPath,
    this.referralCode,
    this.email,
  });

  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String deviceUid;
  final String password;
  final String passwordConfirmation;
  final String platform;
  final String? deviceName;
  final String? fcmToken;
  final String? avatarPath;
  final String? referralCode;
  final String? email;
}
