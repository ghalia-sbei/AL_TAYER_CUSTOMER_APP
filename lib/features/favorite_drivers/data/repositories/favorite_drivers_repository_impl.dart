import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/datasources/favorite_drivers_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/add_favorite_driver_by_phone_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/rate_driver_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_details_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_rating_item_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/favorite_driver_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/rating_tag_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/repositories/favorite_drivers_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class FavoriteDriversRepositoryImpl implements FavoriteDriversRepository {
  FavoriteDriversRepositoryImpl(this._remoteDataSource);

  final FavoriteDriversRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<FavoriteDriverModel>>> getFavoriteDrivers() {
    return _run(() => _remoteDataSource.getFavoriteDrivers());
  }

  @override
  Future<Either<Failure, String>> addFavoriteDriverByPhone(
    AddFavoriteDriverByPhoneRequestModel request,
  ) {
    return _run(() => _remoteDataSource.addFavoriteDriverByPhone(request));
  }

  @override
  Future<Either<Failure, String>> removeFavoriteDriver(int driverId) {
    return _run(() => _remoteDataSource.removeFavoriteDriver(driverId));
  }

  @override
  Future<Either<Failure, DriverDetailsModel>> getDriverDetails(int driverId) {
    return _run(() => _remoteDataSource.getDriverDetails(driverId));
  }

  @override
  Future<Either<Failure, List<DriverRatingItemModel>>> getDriverRatings(
    int driverId,
  ) {
    return _run(() => _remoteDataSource.getDriverRatings(driverId));
  }

  @override
  Future<Either<Failure, List<RatingTagModel>>> getRatingTags() {
    return _run(() => _remoteDataSource.getRatingTags());
  }

  @override
  Future<Either<Failure, String>> rateDriver(
    int driverId,
    RateDriverRequestModel request,
  ) {
    return _run(() => _remoteDataSource.rateDriver(driverId, request));
  }

  Future<Either<Failure, T>> _run<T>(Future<T> Function() request) async {
    try {
      return Right(await request());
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
