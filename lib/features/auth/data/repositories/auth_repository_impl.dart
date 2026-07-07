import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/login_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/sign_up_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_response_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, AuthResponseModel>> login(
    LoginRequestModel request,
  ) async {
    try {
      final response = await _remoteDataSource.login(request);
      return Right(response);
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, AuthResponseModel>> signUp(
    SignUpRequestModel request,
  ) async {
    try {
      final response = await _remoteDataSource.signUp(request);
      return Right(response);
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Failure _mapDioError(DioException error) {
    final message = error.response?.data is Map<String, dynamic>
        ? (error.response!.data as Map<String, dynamic>)['message'] as String?
        : null;

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return const NetworkFailure();
    }

    return ServerFailure(message ?? 'حدث خطأ غير متوقع');
  }
}
