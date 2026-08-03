import 'dart:async';

import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_user_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_password_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/update_profile_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/responses/update_profile_result.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(
    this._remoteDataSource,
    this._authSessionService,
  );

  final ProfileRemoteDataSource _remoteDataSource;
  final AuthSessionService _authSessionService;

  @override
  Future<Either<Failure, AuthUserModel>> getProfile() async {
    return _runProfileRequest(_remoteDataSource.getProfile);
  }

  @override
  Future<Either<Failure, UpdateProfileResult>> updateProfile(
    UpdateProfileRequestModel request,
  ) async {
    try {
      final result = await _remoteDataSource.updateProfile(request);
      final currentUser = _authSessionService.currentUser;

      AuthUserModel updated;
      if (currentUser != null && result.user != null) {
        updated = currentUser.mergeProfile(result.user!);
      } else if (currentUser != null) {
        updated = currentUser;
      } else if (result.user != null) {
        updated = result.user!;
      } else {
        updated = AuthUserModel(
          firstName: request.firstName,
          lastName: request.lastName,
          avatar: '',
          referralCode: '',
          gender: request.gender,
          birthDate: request.birthDate,
        );
      }

      updated = updated.copyWith(
        firstName: request.firstName,
        lastName: request.lastName,
        gender: request.gender ?? updated.gender,
        birthDate: (request.birthDate != null && request.birthDate!.isNotEmpty)
            ? request.birthDate
            : updated.birthDate,
        profileLastUpdated: DateTime.now().toUtc().toIso8601String(),
      );

      await _authSessionService.updateUser(updated);

      // Refresh in the background — never block the success/navigation path.
      unawaited(getProfile());

      return Right(
        UpdateProfileResult(message: result.message, user: updated),
      );
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, AuthUserModel>> deleteAvatar() async {
    try {
      final response = await _remoteDataSource.deleteAvatar();
      final currentUser = _authSessionService.currentUser;
      final merged = (currentUser == null
              ? response
              : currentUser.mergeProfile(response))
          .copyWith(clearAvatar: true);
      await _authSessionService.updateUser(merged);
      return Right(merged);
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> changePassword(
    ChangePasswordRequestModel request,
  ) async {
    return _runVoidRequest(() => _remoteDataSource.changePassword(request));
  }

  @override
  Future<Either<Failure, void>> sendEmailOtp(
    EmailSendOtpRequestModel request,
  ) async {
    return _runVoidRequest(() => _remoteDataSource.sendEmailOtp(request));
  }

  @override
  Future<Either<Failure, void>> verifyEmailOtp(
    EmailVerifyOtpRequestModel request,
  ) async {
    return _runVoidRequest(() => _remoteDataSource.verifyEmailOtp(request));
  }

  @override
  Future<Either<Failure, void>> sendChangePhoneOtp(
    ChangePhoneSendOtpRequestModel request,
  ) async {
    return _runVoidRequest(() => _remoteDataSource.sendChangePhoneOtp(request));
  }

  @override
  Future<Either<Failure, void>> verifyChangePhoneOtp(
    ChangePhoneVerifyOtpRequestModel request,
  ) async {
    return _runVoidRequest(
      () => _remoteDataSource.verifyChangePhoneOtp(request),
    );
  }

  Future<Either<Failure, AuthUserModel>> _runProfileRequest(
    Future<AuthUserModel> Function() request,
  ) async {
    try {
      final response = await request();
      final currentUser = _authSessionService.currentUser;
      final merged = currentUser == null
          ? response
          : currentUser.mergeProfile(response);
      await _authSessionService.updateUser(merged);
      return Right(merged);
    } on DioException catch (error) {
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
