import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/cancellation_reason_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/orders_page_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._remoteDataSource);

  final OrdersRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, OrdersPageModel>> listOrders({
    String? tab,
    int page = 1,
    int perPage = 20,
  }) => _run(
    () => _remoteDataSource.listOrders(tab: tab, page: page, perPage: perPage),
  );

  @override
  Future<Either<Failure, OrderModel>> getOrder(int id) =>
      _run(() => _remoteDataSource.getOrder(id));

  @override
  Future<Either<Failure, CancellationReasonsGroupedModel>>
  getCancellationReasons() =>
      _run(() => _remoteDataSource.getCancellationReasons());

  @override
  Future<Either<Failure, String>> cancelOrder(
    int id, {
    required int cancellationReasonId,
    String? description,
  }) => _run(
    () => _remoteDataSource.cancelOrder(
      id,
      cancellationReasonId: cancellationReasonId,
      description: description,
    ),
  );

  @override
  Future<Either<Failure, String>> editOrder(
    int id, {
    List<Map<String, dynamic>>? stops,
    List<Map<String, dynamic>>? services,
  }) => _run(
    () => _remoteDataSource.editOrder(
      id,
      stops: stops,
      services: services,
    ),
  );

  @override
  Future<Either<Failure, String>> addTip(int id, {required num amount}) =>
      _run(() => _remoteDataSource.addTip(id, amount: amount));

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
    final message =
        apiMessage ??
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
