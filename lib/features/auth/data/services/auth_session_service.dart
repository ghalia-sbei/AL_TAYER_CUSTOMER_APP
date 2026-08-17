import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_response_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_user_model.dart';
import 'package:flutter/foundation.dart';

class AuthSessionService extends ChangeNotifier {
  AuthSessionService(this._localDataSource);

  final AuthLocalDataSource _localDataSource;

  bool _isAuthenticated = false;
  AuthUserModel? _currentUser;

  bool get isAuthenticated => _isAuthenticated;
  AuthUserModel? get currentUser => _currentUser;

  Future<void> initialize() async {
    final accessToken = await _localDataSource.getAccessToken();
    _isAuthenticated = accessToken != null && accessToken.isNotEmpty;
    _currentUser = await _localDataSource.getUser();
    notifyListeners();
  }

  Future<void> saveSession(
    AuthResponseModel response, {
    String? phoneNumber,
    String? email,
  }) async {
    // Refresh/profile-shaped payloads may omit `id`; never drop the session id.
    final previous = _currentUser;
    final merged = previous == null
        ? response.user
        : previous.mergeProfile(response.user);
    final user = merged.copyWith(
      id: response.user.id ?? previous?.id ?? merged.id,
      phoneNumber:
          phoneNumber ?? response.user.phoneNumber ?? previous?.phoneNumber,
      email: email ?? response.user.email ?? previous?.email,
    );

    await Future.wait([
      _localDataSource.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      ),
      _localDataSource.saveUser(user),
    ]);

    _isAuthenticated = true;
    _currentUser = user;
    notifyListeners();
  }

  Future<void> updateUser(AuthUserModel user) async {
    await _localDataSource.saveUser(user);
    _currentUser = user;
    notifyListeners();
  }

  Future<void> logout() async {
    await _localDataSource.clearSession();
    _isAuthenticated = false;
    _currentUser = null;
    notifyListeners();
  }
}
