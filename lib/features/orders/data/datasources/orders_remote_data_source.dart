import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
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

  Future<String> cancelOrder(int id, {required String reason, String? description});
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
  Future<String> cancelOrder(
    int id, {
    required String reason,
    String? description,
  }) async {
    final body = <String, dynamic>{'reason': reason};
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
