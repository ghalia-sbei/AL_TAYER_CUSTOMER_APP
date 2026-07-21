class LoginRequestModel {
  const LoginRequestModel({
    required this.identifier,
    required this.password,
    required this.deviceUid,
    this.fcmToken,
    this.platform,
    this.deviceName,
  });

  final String identifier;
  final String password;
  final String deviceUid;
  final String? fcmToken;
  final String? platform;
  final String? deviceName;

  Map<String, dynamic> toJson() => {
    'identifier': identifier,
    'password': password,
    'device_uid': deviceUid,
    if (fcmToken != null) 'fcm_token': fcmToken,
    if (platform != null) 'platform': platform,
    if (deviceName != null) 'device_name': deviceName,
  };
}
