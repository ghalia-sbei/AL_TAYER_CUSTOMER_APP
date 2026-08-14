import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/datasources/place_order_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/cargo_category_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/coupon_validation_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/handling_instruction_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/lookup_band_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/pricing_estimate_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_service_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_type_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/repositories/place_order_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class PlaceOrderRepositoryImpl implements PlaceOrderRepository {
  PlaceOrderRepositoryImpl(this._remoteDataSource);

  final PlaceOrderRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<VehicleTypeModel>>> getVehicleTypes() =>
      _run(() => _remoteDataSource.getVehicleTypes());

  @override
  Future<Either<Failure, List<VehicleServiceModel>>> getVehicleServices(
    int vehicleTypeId,
  ) =>
      _run(() => _remoteDataSource.getVehicleServices(vehicleTypeId));

  @override
  Future<Either<Failure, List<CargoCategoryModel>>> getCargoCategories() =>
      _run(() => _remoteDataSource.getCargoCategories());

  @override
  Future<Either<Failure, List<HandlingInstructionModel>>>
      getHandlingInstructions() =>
          _run(() => _remoteDataSource.getHandlingInstructions());

  @override
  Future<Either<Failure, List<LookupBandModel>>> getDeclaredValueBands() =>
      _run(() => _remoteDataSource.getDeclaredValueBands());

  @override
  Future<Either<Failure, List<LookupBandModel>>> getWeightBands() =>
      _run(() => _remoteDataSource.getWeightBands());

  @override
  Future<Either<Failure, PricingEstimateModel>> getEstimate(
    Map<String, dynamic> body,
  ) =>
      _run(() => _remoteDataSource.getEstimate(body));

  @override
  Future<Either<Failure, CouponValidationModel>> validateCoupon({
    required String code,
    required double subtotal,
  }) =>
      _run(
        () => _remoteDataSource.validateCoupon(
          code: code,
          subtotal: subtotal,
        ),
      );

  @override
  Future<Either<Failure, OrderModel>> createOrder(FormData formData) =>
      _run(() => _remoteDataSource.createOrder(formData));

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
