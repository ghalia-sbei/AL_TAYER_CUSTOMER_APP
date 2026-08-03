import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/check_referral_code_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/forget_password_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/login_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/refresh_token_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/reset_password_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/sign_up_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_response_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/forgot_password_verify_otp_response_model.dart';
import 'package:dio/dio.dart';

abstract class AuthRemoteDataSource {
  Future<void> sendOtp(SendOtpRequestModel request);

  Future<void> verifyOtp(VerifyOtpRequestModel request);

  Future<AuthResponseModel> signUp(SignUpRequestModel request);

  Future<void> checkReferralCode(CheckReferralCodeRequestModel request);

  Future<AuthResponseModel> login(LoginRequestModel request);

  Future<AuthResponseModel> refreshToken(RefreshTokenRequestModel request);

  Future<void> logout();

  Future<void> logoutAll();

  Future<void> sendForgotPasswordOtp(ForgetPasswordRequestModel request);

  Future<ForgotPasswordVerifyOtpResponseModel> verifyForgotPasswordOtp(
    VerifyOtpRequestModel request,
  );

  Future<void> resetPassword(ResetPasswordRequestModel request);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<void> sendOtp(SendOtpRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.sendOtp,
      data: request.toJson(),
      options: Options(extra: const {'skipAuth': true}),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> verifyOtp(VerifyOtpRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.verifyOtp,
      data: request.toJson(),
      options: Options(extra: const {'skipAuth': true}),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<AuthResponseModel> signUp(SignUpRequestModel request) async {
    final formData = FormData.fromMap({
      'first_name': request.firstName,
      'last_name': request.lastName,
      'phone_number': request.phoneNumber,
      'device_uid': request.deviceUid,
      'password': request.password,
      'password_confirmation': request.passwordConfirmation,
      'platform': request.platform,
      if (request.deviceName != null) 'device_name': request.deviceName,
      if (request.fcmToken != null) 'fcm_token': request.fcmToken,
      if (request.email != null && request.email!.isNotEmpty)
        'email': request.email,
      if (request.referralCode != null && request.referralCode!.isNotEmpty)
        'referral_code': request.referralCode,
      if (request.avatarPath != null)
        'avatar': await MultipartFile.fromFile(request.avatarPath!),
    });

    final response = await _dio.post(
      ApiEndpoints.signUp,
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
        extra: const {'skipAuth': true},
      ),
    );

    return _parseAuthResponse(response.data);
  }

  @override
  Future<void> checkReferralCode(CheckReferralCodeRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.validateReferralCode,
      data: request.toJson(),
      options: Options(extra: const {'skipAuth': true}),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<AuthResponseModel> login(LoginRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.login,
      data: request.toJson(),
      options: Options(extra: const {'skipAuth': true}),
    );
    return _parseAuthResponse(response.data);
  }

  @override
  Future<AuthResponseModel> refreshToken(RefreshTokenRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.refresh,
      data: request.toJson(),
      options: Options(extra: const {'skipAuthRefresh': true}),
    );
    return _parseAuthResponse(response.data);
  }

  @override
  Future<void> logout() async {
    final response = await _dio.post(
      ApiEndpoints.logout,
      options: Options(extra: const {'skipAuthRefresh': true}),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> logoutAll() async {
    final response = await _dio.post(
      ApiEndpoints.logoutAll,
      options: Options(extra: const {'skipAuthRefresh': true}),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> sendForgotPasswordOtp(ForgetPasswordRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.forgotPasswordSendOtp,
      data: request.toJson(),
      options: Options(extra: const {'skipAuth': true}),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<ForgotPasswordVerifyOtpResponseModel> verifyForgotPasswordOtp(
    VerifyOtpRequestModel request,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.forgotPasswordVerifyOtp,
      data: request.toJson(),
      options: Options(extra: const {'skipAuth': true}),
    );
    return _parseForgotPasswordVerifyOtpResponse(response.data);
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.forgotPasswordReset,
      data: request.toJson(),
      options: Options(extra: const {'skipAuth': true}),
    );
    _ensureSuccess(response.data);
  }

  ForgotPasswordVerifyOtpResponseModel _parseForgotPasswordVerifyOtpResponse(
    dynamic data,
  ) {
    final parsed = ApiResponseModel<ForgotPasswordVerifyOtpResponseModel>.fromJson(
      data as Map<String, dynamic>,
      fromJsonT: ForgotPasswordVerifyOtpResponseModel.fromJson,
    );

    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: parsed.message,
      );
    }

    return parsed.data!;
  }

  AuthResponseModel _parseAuthResponse(dynamic data) {
    final parsed = ApiResponseModel<AuthResponseModel>.fromJson(
      data as Map<String, dynamic>,
      fromJsonT: AuthResponseModel.fromJson,
    );

    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: parsed.message,
      );
    }

    return parsed.data!;
  }

  void _ensureSuccess(dynamic data) {
    if (data is! Map) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: 'حدث خطأ غير متوقع',
      );
    }

    final parsed = ApiResponseModel<void>.fromJson(
      Map<String, dynamic>.from(data),
    );

    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: parsed.message.isNotEmpty
            ? parsed.message
            : 'حدث خطأ غير متوقع',
      );
    }
  }
}
