import 'dart:convert';

import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_user_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class AuthLocalDataSource {
  Future<String?> getAccessToken();

  Future<String?> getRefreshToken();

  Future<AuthUserModel?> getUser();

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<void> saveUser(AuthUserModel user);

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._storage);

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userKey = 'auth_user';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: _accessTokenKey);
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<AuthUserModel?> getUser() async {
    try {
      final rawUser = await _storage.read(key: _userKey);
      if (rawUser == null || rawUser.isEmpty) {
        return null;
      }

      final decoded = jsonDecode(rawUser) as Map<String, dynamic>;
      return AuthUserModel.fromJson(decoded);
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await Future.wait([
        _storage.write(key: _accessTokenKey, value: accessToken),
        _storage.write(key: _refreshTokenKey, value: refreshToken),
      ]);
    } on MissingPluginException {
      // Ignored for unsupported platforms/tests.
    }
  }

  @override
  Future<void> saveUser(AuthUserModel user) async {
    try {
      await _storage.write(
        key: _userKey,
        value: jsonEncode(user.toJson()),
      );
    } on MissingPluginException {
      // Ignored for unsupported platforms/tests.
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      await Future.wait([
        _storage.delete(key: _accessTokenKey),
        _storage.delete(key: _refreshTokenKey),
        _storage.delete(key: _userKey),
      ]);
    } on MissingPluginException {
      // Ignored for unsupported platforms/tests.
    }
  }
}
