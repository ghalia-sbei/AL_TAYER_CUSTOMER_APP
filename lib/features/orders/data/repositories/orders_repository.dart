import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/cancellation_reason_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/orders_page_model.dart';
import 'package:dartz/dartz.dart';

abstract class OrdersRepository {
  Future<Either<Failure, OrdersPageModel>> listOrders({
    String? tab,
    int page = 1,
    int perPage = 20,
  });

  Future<Either<Failure, OrderModel>> getOrder(int id);

  Future<Either<Failure, CancellationReasonsGroupedModel>>
      getCancellationReasons();

  Future<Either<Failure, String>> cancelOrder(
    int id, {
    required int cancellationReasonId,
    String? description,
  });

  Future<Either<Failure, String>> editOrder(
    int id, {
    List<Map<String, dynamic>>? stops,
    List<Map<String, dynamic>>? services,
  });

  Future<Either<Failure, String>> addTip(int id, {required num amount});
}
