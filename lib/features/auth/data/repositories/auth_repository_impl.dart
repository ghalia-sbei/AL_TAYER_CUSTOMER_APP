import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/core/utils/identifier_utils.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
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
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/customer_profile_service.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._authSessionService,
    this._customerProfileService,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final AuthSessionService _authSessionService;
  final CustomerProfileService _customerProfileService;

  @override
  Future<Either<Failure, void>> sendOtp(SendOtpRequestModel request) async {
    return _runVoidRequest(() => _remoteDataSource.sendOtp(request));
  }

  @override
  Future<Either<Failure, void>> verifyOtp(VerifyOtpRequestModel request) async {
    return _runVoidRequest(() => _remoteDataSource.verifyOtp(request));
  }

  @override
  Future<Either<Failure, AuthResponseModel>> signUp(
    SignUpRequestModel request,
  ) async {
    return _runAuthRequest(
      () => _remoteDataSource.signUp(request),
      phoneNumber: request.phoneNumber,
      email: request.email,
    );
  }

  @override
  Future<Either<Failure, void>> checkReferralCode(
    CheckReferralCodeRequestModel request,
  ) async {
    return _runVoidRequest(() => _remoteDataSource.checkReferralCode(request));
  }

  @override
  Future<Either<Failure, AuthResponseModel>> login(
    LoginRequestModel request,
  ) async {
    return _runAuthRequest(
      () => _remoteDataSource.login(request),
      phoneNumber: IdentifierUtils.phoneFromIdentifier(request.identifier),
      email: IdentifierUtils.emailFromIdentifier(request.identifier),
    );
  }

  @override
  Future<Either<Failure, AuthResponseModel>> refreshToken(
    RefreshTokenRequestModel request,
  ) async {
    return _runAuthRequest(
      () => _remoteDataSource.refreshToken(request),
      persistSession: true,
    );
  }

  @override
  Future<Either<Failure, void>> logout() async {
    return _runLogoutRequest(_remoteDataSource.logout);
  }

  @override
  Future<Either<Failure, void>> logoutAll() async {
    return _runLogoutRequest(_remoteDataSource.logoutAll);
  }

  @override
  Future<Either<Failure, void>> sendForgotPasswordOtp(
    ForgetPasswordRequestModel request,
  ) async {
    return _runVoidRequest(
      () => _remoteDataSource.sendForgotPasswordOtp(request),
    );
  }

  @override
  Future<Either<Failure, ForgotPasswordVerifyOtpResponseModel>>
  verifyForgotPasswordOtp(VerifyOtpRequestModel request) async {
    try {
      final response = await _remoteDataSource.verifyForgotPasswordOtp(request);
      return Right(response);
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(
    ResetPasswordRequestModel request,
  ) async {
    return _runVoidRequest(() => _remoteDataSource.resetPassword(request));
  }

  Future<Either<Failure, void>> _runLogoutRequest(
    Future<void> Function() request,
  ) async {
    try {
      await request();
      await _authSessionService.logout();
      _customerProfileService.reset();
      return const Right(null);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await _authSessionService.logout();
        _customerProfileService.reset();
        return const Right(null);
      }
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Future<Either<Failure, void>> _runVoidRequest(
    Future<void> Function() request,
  ) async {
    try {
      await request();
      return const Right(null);
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Future<Either<Failure, AuthResponseModel>> _runAuthRequest(
    Future<AuthResponseModel> Function() request, {
    bool persistSession = true,
    String? phoneNumber,
    String? email,
  }) async {
    try {
      final response = await request();
      if (persistSession) {
        await _authSessionService.saveSession(
          response,
          phoneNumber: phoneNumber,
          email: email,
        );
      }
      return Right(response);
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Failure _mapDioError(DioException error) {
    final responseData = error.response?.data;
    final apiMessage = ApiErrorParser.extractMessage(responseData);
    final message = apiMessage ??
        (error.type == DioExceptionType.badResponse
            ? 'حدث خطأ غير متوقع'
            : error.message) ??
        'حدث خطأ غير متوقع';

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      if (kDebugMode && message.isNotEmpty) {
        return NetworkFailure('تعذر الاتصال بالخادم: $message');
      }
      return const NetworkFailure();
    }

    if (error.response?.statusCode == 422) {
      return ValidationFailure(message);
    }

    return ServerFailure(message);
  }
}
