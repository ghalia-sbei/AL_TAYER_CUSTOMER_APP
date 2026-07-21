class RefreshTokenRequestModel {
  const RefreshTokenRequestModel({
    required this.refreshToken,
    required this.deviceUid,
  });

  final String refreshToken;
  final String deviceUid;

  Map<String, dynamic> toJson() => {
    'refresh_token': refreshToken,
    'device_uid': deviceUid,
  };
}
