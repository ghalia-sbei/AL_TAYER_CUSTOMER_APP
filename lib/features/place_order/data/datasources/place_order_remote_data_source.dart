import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/cargo_category_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/coupon_validation_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/handling_instruction_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/lookup_band_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/pricing_estimate_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_service_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_type_model.dart';
import 'package:dio/dio.dart';

abstract class PlaceOrderRemoteDataSource {
  Future<List<VehicleTypeModel>> getVehicleTypes();
  Future<List<VehicleServiceModel>> getVehicleServices(int vehicleTypeId);
  Future<List<CargoCategoryModel>> getCargoCategories();
  Future<List<HandlingInstructionModel>> getHandlingInstructions();
  Future<List<LookupBandModel>> getDeclaredValueBands();
  Future<List<LookupBandModel>> getWeightBands();
  Future<PricingEstimateModel> getEstimate(Map<String, dynamic> body);
  Future<CouponValidationModel> validateCoupon({
    required String code,
    required double subtotal,
  });
  Future<OrderModel> createOrder(FormData formData);
}

class PlaceOrderRemoteDataSourceImpl implements PlaceOrderRemoteDataSource {
  PlaceOrderRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;
  Dio get _dio => _dioClient.dio;

  @override
  Future<List<VehicleTypeModel>> getVehicleTypes() async {
    final response = await _dio.get(ApiEndpoints.lookupsVehicleTypes);
    final data = _ensureSuccessMap(response.data);
    return _parseWrappedList(
      data['data'],
      key: 'vehicle_types',
      map: VehicleTypeModel.fromJson,
    );
  }

  @override
  Future<List<VehicleServiceModel>> getVehicleServices(
    int vehicleTypeId,
  ) async {
    final response = await _dio.get(
      ApiEndpoints.lookupsVehicleTypeServices(vehicleTypeId),
    );
    final data = _ensureSuccessMap(response.data);
    return _parseWrappedList(
      data['data'],
      key: 'services',
      map: VehicleServiceModel.fromJson,
    );
  }

  @override
  Future<List<CargoCategoryModel>> getCargoCategories() async {
    final response = await _dio.get(ApiEndpoints.lookupsCargoCategories);
    final data = _ensureSuccessMap(response.data);
    return _parseWrappedList(
      data['data'],
      key: 'cargo_categories',
      map: CargoCategoryModel.fromJson,
    );
  }

  @override
  Future<List<HandlingInstructionModel>> getHandlingInstructions() async {
    final response = await _dio.get(ApiEndpoints.lookupsHandlingInstructions);
    final data = _ensureSuccessMap(response.data);
    return _parseWrappedList(
      data['data'],
      key: 'handling_instructions',
      map: HandlingInstructionModel.fromJson,
    );
  }

  @override
  Future<List<LookupBandModel>> getDeclaredValueBands() async {
    final response = await _dio.get(ApiEndpoints.lookupsDeclaredValueBands);
    final data = _ensureSuccessMap(response.data);
    return _parseWrappedList(
      data['data'],
      key: 'declared_value_bands',
      map: LookupBandModel.fromJson,
    );
  }

  @override
  Future<List<LookupBandModel>> getWeightBands() async {
    final response = await _dio.get(ApiEndpoints.lookupsWeightBands);
    final data = _ensureSuccessMap(response.data);
    return _parseWrappedList(
      data['data'],
      key: 'weight_bands',
      map: LookupBandModel.fromJson,
    );
  }

  @override
  Future<PricingEstimateModel> getEstimate(Map<String, dynamic> body) async {
    final response = await _dio.post(
      ApiEndpoints.customerPricingEstimate,
      data: body,
    );
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];
    if (raw is Map<String, dynamic>) {
      return PricingEstimateModel.fromJson(raw);
    }
    if (raw is Map) {
      return PricingEstimateModel.fromJson(Map<String, dynamic>.from(raw));
    }
    if (data.containsKey('regular') ||
        data.containsKey('priority') ||
        data.containsKey('pricing_rule_id')) {
      return PricingEstimateModel.fromJson(data);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      message: 'استجابة غير صالحة من الخادم',
    );
  }

  @override
  Future<CouponValidationModel> validateCoupon({
    required String code,
    required double subtotal,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.customerCouponsValidate,
      data: {'code': code, 'subtotal': subtotal},
    );
    final data = _ensureSuccessMap(response.data);
    return CouponValidationModel.fromJson(
      data['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<OrderModel> createOrder(FormData formData) async {
    final response = await _dio.post(
      ApiEndpoints.customerOrders,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    final data = _ensureSuccessMap(response.data);
    return OrderModel.fromJson(data['data'] as Map<String, dynamic>);
  }

  List<T> _parseWrappedList<T>(
    dynamic rawData, {
    required String key,
    required T Function(Map<String, dynamic>) map,
  }) {
    final rawList = rawData is Map<String, dynamic>
        ? rawData[key]
        : rawData;
    if (rawList is! List) return <T>[];
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(map)
        .toList();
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
