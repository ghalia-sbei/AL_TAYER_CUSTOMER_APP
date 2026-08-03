import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_user_model.dart';

class UpdateProfileResult {
  const UpdateProfileResult({
    required this.message,
    this.user,
  });

  final String message;

  /// May be null when the API returns `data: null` on success.
  final AuthUserModel? user;
}
