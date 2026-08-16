import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/cancellation_reason_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/orders_page_model.dart';
import 'package:dio/dio.dart';

abstract class OrdersRemoteDataSource {
  Future<OrdersPageModel> listOrders({
    String? tab,
    int page = 1,
    int perPage = 20,
  });

  Future<OrderModel> getOrder(int id);

  Future<CancellationReasonsGroupedModel> getCancellationReasons();

  Future<String> cancelOrder(
    int id, {
    required int cancellationReasonId,
    String? description,
  });

  /// PATCH `/v1/customer/orders/{id}` — one-time edit (stops and/or services).
  Future<String> editOrder(
    int id, {
    List<Map<String, dynamic>>? stops,
    List<Map<String, dynamic>>? services,
  });

  /// PATCH `/v1/customer/orders/{id}/tip` — `{ "amount": 2000 }`.
  Future<String> addTip(int id, {required num amount});
}

class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  OrdersRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;
  Dio get _dio => _dioClient.dio;

  @override
  Future<OrdersPageModel> listOrders({
    String? tab,
    int page = 1,
    int perPage = 20,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (tab != null && tab.isNotEmpty) params['tab'] = tab;

    final response = await _dio.get(
      ApiEndpoints.customerOrders,
      queryParameters: params,
    );
    final data = _ensureSuccessMap(response.data);
    return OrdersPageModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<OrderModel> getOrder(int id) async {
    final response = await _dio.get(ApiEndpoints.customerOrder(id));
    final data = _ensureSuccessMap(response.data);
    return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CancellationReasonsGroupedModel> getCancellationReasons() async {
    final response = await _dio.get(ApiEndpoints.lookupsCancellationReasons);
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];
    if (raw is Map<String, dynamic>) {
      return CancellationReasonsGroupedModel.fromJson(raw);
    }
    if (raw is Map) {
      return CancellationReasonsGroupedModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }
    return const CancellationReasonsGroupedModel();
  }

  @override
  Future<String> cancelOrder(
    int id, {
    required int cancellationReasonId,
    String? description,
  }) async {
    final body = <String, dynamic>{
      'cancellation_reason_id': cancellationReasonId,
    };
    if (description != null && description.isNotEmpty) {
      body['description'] = description;
    }
    final response = await _dio.patch(
      ApiEndpoints.customerOrderCancel(id),
      data: body,
    );
    final data = _ensureSuccessMap(response.data);
    return (data['message'] as String?) ?? 'تم إلغاء الطلب بنجاح.';
  }

  @override
  Future<String> editOrder(
    int id, {
    List<Map<String, dynamic>>? stops,
    List<Map<String, dynamic>>? services,
  }) async {
    final body = <String, dynamic>{};
    if (stops != null) body['stops'] = stops;
    if (services != null) body['services'] = services;

    final response = await _dio.patch(
      ApiEndpoints.customerOrder(id),
      data: body,
    );
    final data = _ensureSuccessMap(response.data);
    return (data['message'] as String?) ?? 'تم تعديل الطلب بنجاح.';
  }

  @override
  Future<String> addTip(int id, {required num amount}) async {
    final response = await _dio.patch(
      ApiEndpoints.customerOrderTip(id),
      data: {'amount': amount},
    );
    final data = _ensureSuccessMap(response.data);
    return (data['message'] as String?) ?? 'تمت إضافة الإكرامية بنجاح.';
  }

  Map<String, dynamic> _ensureSuccessMap(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: 'استجابة غير صالحة من الخادم',
      );
    }
    if (data['success'] != true) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: (data['message'] as String?) ?? 'حدث خطأ غير متوقع',
      );
    }
    return data;
  }
}
