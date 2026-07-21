import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_user_model.dart';

class AuthResponseModel {
  const AuthResponseModel({
    required this.accessToken,
    required this.tokenType,
    required this.refreshToken,
    required this.user,
    required this.deviceId,
  });

  final String accessToken;
  final String tokenType;
  final String refreshToken;
  final AuthUserModel user;
  final int deviceId;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      refreshToken: json['refresh_token'] as String,
      user: AuthUserModel.fromJson(json['user'] as Map<String, dynamic>),
      deviceId: json['device_id'] as int? ?? 0,
    );
  }
}
