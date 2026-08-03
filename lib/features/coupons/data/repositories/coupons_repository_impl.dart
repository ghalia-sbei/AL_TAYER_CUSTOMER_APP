import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/coupons/data/datasources/coupons_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/requests/redeem_coupon_request_model.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/responses/coupon_model.dart';
import 'package:al_tayer_customer_app/features/coupons/data/repositories/coupons_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class CouponsRepositoryImpl implements CouponsRepository {
  CouponsRepositoryImpl(this._remoteDataSource);

  final CouponsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, CouponsListModel>> getMyCoupons() {
    return _run(() => _remoteDataSource.getMyCoupons());
  }

  @override
  Future<Either<Failure, String>> redeemCoupon(
    RedeemCouponRequestModel request,
  ) {
    return _run(() => _remoteDataSource.redeemCoupon(request));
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
        error.message ??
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
