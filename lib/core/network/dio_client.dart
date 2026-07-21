import 'package:al_tayer_customer_app/core/constants/api_config.dart';
import 'package:al_tayer_customer_app/core/network/interceptors/auth_interceptor.dart';
import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class DioClient {
  DioClient({
    required AuthLocalDataSource localDataSource,
    required AuthSessionService authSessionService,
    required DeviceInfoService deviceInfoService,
    String? baseUrl,
  }) {
    final resolvedBaseUrl = baseUrl ?? ApiConfig.baseUrl;

    if (kDebugMode) {
      // ignore: avoid_print
      print('[DioClient] baseUrl: $resolvedBaseUrl');
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: resolvedBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': 'ar',
        },
      ),
    );

    _refreshDio = Dio(
      BaseOptions(
        baseUrl: resolvedBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': 'ar',
        },
      ),
    );

    _dio.interceptors.addAll([
      if (kDebugMode) LogInterceptor(requestBody: true, responseBody: true),
      AuthInterceptor(localDataSource),
      TokenRefreshInterceptor(
        dio: _dio,
        refreshDio: _refreshDio,
        localDataSource: localDataSource,
        authSessionService: authSessionService,
        deviceInfoService: deviceInfoService,
      ),
    ]);
  }

  late final Dio _dio;
  late final Dio _refreshDio;

  Dio get dio => _dio;
}
