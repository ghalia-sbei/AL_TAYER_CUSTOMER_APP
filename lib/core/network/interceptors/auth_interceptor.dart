import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/refresh_token_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_response_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:dio/dio.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._localDataSource);

  final AuthLocalDataSource _localDataSource;

  // automatically adds Authorization: Bearer <access_token> to every request
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] == true) {
      return handler.next(options);
    }

    final accessToken = await _localDataSource.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    handler.next(options);
  }
}

//if any request gets 401, it:
//calls refresh once,
//stores the new tokens,
//retries the original request,
//if refresh fails - logs out (clears tokens) so the router redirects to login.
class TokenRefreshInterceptor extends QueuedInterceptor {
  TokenRefreshInterceptor({
    required Dio dio,
    required Dio refreshDio,
    required AuthLocalDataSource localDataSource,
    required AuthSessionService authSessionService,
    required DeviceInfoService deviceInfoService,
  }) : _dio = dio,
       _refreshDio = refreshDio,
       _localDataSource = localDataSource,
       _authSessionService = authSessionService,
       _deviceInfoService = deviceInfoService;

  final Dio _dio;
  final Dio _refreshDio;
  final AuthLocalDataSource _localDataSource;
  final AuthSessionService _authSessionService;
  final DeviceInfoService _deviceInfoService;

  Future<void>? _refreshFuture;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final requestOptions = err.requestOptions;
    if (requestOptions.extra['skipAuth'] == true ||
        requestOptions.extra['skipAuthRefresh'] == true ||
        requestOptions.path.contains(ApiEndpoints.refresh)) {
      return handler.next(err);
    }

    try {
      await _refreshTokensIfNeeded();
      final accessToken = await _localDataSource.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        await _authSessionService.logout();
        return handler.next(err);
      }

      requestOptions.headers['Authorization'] = 'Bearer $accessToken';
      final response = await _dio.fetch(requestOptions);
      return handler.resolve(response);
    } catch (_) {
      await _authSessionService.logout();
      return handler.next(err);
    }
  }

  Future<void> _refreshTokensIfNeeded() async {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }

    _refreshFuture = _performRefresh();
    try {
      await _refreshFuture;
    } finally {
      _refreshFuture = null;
    }
  }

  Future<void> _performRefresh() async {
    final refreshToken = await _localDataSource.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw Exception('Missing refresh token');
    }

    final deviceUid = await _deviceInfoService.getDeviceUid();
    final refreshResponse = await _refreshDio.post(
      ApiEndpoints.refresh,
      data: RefreshTokenRequestModel(
        refreshToken: refreshToken,
        deviceUid: deviceUid,
      ).toJson(),
    );

    final parsed = ApiResponseModel<AuthResponseModel>.fromJson(
      refreshResponse.data as Map<String, dynamic>,
      fromJsonT: AuthResponseModel.fromJson,
    );

    if (!parsed.success || parsed.data == null) {
      throw Exception(parsed.message);
    }

    await _authSessionService.saveSession(parsed.data!);
  }
}
