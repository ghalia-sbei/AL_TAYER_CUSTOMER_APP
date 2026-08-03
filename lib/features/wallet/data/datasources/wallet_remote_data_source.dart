import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/wallet/data/models/responses/wallet_model.dart';
import 'package:al_tayer_customer_app/features/wallet/data/models/responses/wallet_transaction_model.dart';
import 'package:dio/dio.dart';

abstract class WalletRemoteDataSource {
  Future<WalletModel> getWallet();

  Future<List<WalletTransactionModel>> getTransactions({
    String? type,
    String? direction,
  });
}

class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  WalletRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<WalletModel> getWallet() async {
    final response = await _dio.get(ApiEndpoints.customerWallet);
    final parsed = ApiResponseModel<WalletModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: WalletModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.customerWallet),
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<List<WalletTransactionModel>> getTransactions({
    String? type,
    String? direction,
  }) async {
    final queryParameters = <String, dynamic>{};
    if (type != null && type.isNotEmpty) {
      queryParameters['type'] = type;
    }
    if (direction != null && direction.isNotEmpty) {
      queryParameters['direction'] = direction;
    }

    final response = await _dio.get(
      ApiEndpoints.customerWalletTransactions,
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];
    final list = raw is Map<String, dynamic> ? raw['data'] : null;
    if (list is! List) return const [];
    return _asMapList(list).map(WalletTransactionModel.fromJson).toList();
  }

  List<Map<String, dynamic>> _asMapList(List<dynamic> raw) {
    final items = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        items.add(item);
      } else if (item is Map) {
        items.add(Map<String, dynamic>.from(item));
      }
    }
    return items;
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
