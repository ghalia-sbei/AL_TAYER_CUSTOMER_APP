import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/add_favorite_driver_by_phone_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/rate_driver_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_details_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_rating_item_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/favorite_driver_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/rating_tag_model.dart';
import 'package:dio/dio.dart';

abstract class FavoriteDriversRemoteDataSource {
  Future<List<FavoriteDriverModel>> getFavoriteDrivers();

  Future<String> addFavoriteDriverByPhone(
    AddFavoriteDriverByPhoneRequestModel request,
  );

  Future<String> removeFavoriteDriver(int driverId);

  Future<DriverDetailsModel> getDriverDetails(int driverId);

  Future<List<DriverRatingItemModel>> getDriverRatings(int driverId);

  Future<List<RatingTagModel>> getRatingTags();

  Future<String> rateDriver(int driverId, RateDriverRequestModel request);
}

class FavoriteDriversRemoteDataSourceImpl
    implements FavoriteDriversRemoteDataSource {
  FavoriteDriversRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<List<FavoriteDriverModel>> getFavoriteDrivers() async {
    final response = await _dio.get(ApiEndpoints.favoriteDrivers);
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];
    final list = raw is Map<String, dynamic> ? raw['favorite_drivers'] : null;
    if (list is! List) return const [];
    return _asMapList(list).map(FavoriteDriverModel.fromJson).toList();
  }

  @override
  Future<String> addFavoriteDriverByPhone(
    AddFavoriteDriverByPhoneRequestModel request,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.favoriteDriversByPhone,
      data: request.toJson(),
    );
    final parsed = ApiResponseModel<void>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(
          path: ApiEndpoints.favoriteDriversByPhone,
        ),
        message: parsed.message,
      );
    }
    return parsed.message.isNotEmpty
        ? parsed.message
        : 'تمت إضافة السائق إلى المفضلة.';
  }

  @override
  Future<String> removeFavoriteDriver(int driverId) async {
    final response = await _dio.delete(ApiEndpoints.favoriteDriver(driverId));
    final parsed = ApiResponseModel<void>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(
          path: ApiEndpoints.favoriteDriver(driverId),
        ),
        message: parsed.message,
      );
    }
    return parsed.message.isNotEmpty
        ? parsed.message
        : 'تمت إزالة السائق من المفضلة.';
  }

  @override
  Future<DriverDetailsModel> getDriverDetails(int driverId) async {
    final response = await _dio.get(ApiEndpoints.customerDriver(driverId));
    final parsed = ApiResponseModel<DriverDetailsModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: DriverDetailsModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(
          path: ApiEndpoints.customerDriver(driverId),
        ),
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<List<DriverRatingItemModel>> getDriverRatings(int driverId) async {
    final response = await _dio.get(
      ApiEndpoints.customerDriverRatings(driverId),
    );
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];
    final list = raw is Map<String, dynamic> ? raw['data'] : null;
    if (list is! List) return const [];
    return _asMapList(list).map(DriverRatingItemModel.fromJson).toList();
  }

  @override
  Future<List<RatingTagModel>> getRatingTags() async {
    final response = await _dio.get(ApiEndpoints.lookupsRatingTags);
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];
    final list = raw is Map<String, dynamic> ? raw['rating_tags'] : null;
    if (list is! List) return const [];
    return _asMapList(list)
        .map(RatingTagModel.fromJson)
        .where((tag) => tag.id > 0 && tag.name.isNotEmpty)
        .toList();
  }

  @override
  Future<String> rateDriver(
    int driverId,
    RateDriverRequestModel request,
  ) async {
    final path = ApiEndpoints.customerDriverRatings(driverId);
    final response = await _dio.post(path, data: request.toJson());
    final parsed = ApiResponseModel<void>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        message: parsed.message,
      );
    }
    return parsed.message.isNotEmpty
        ? parsed.message
        : 'يعطيك العافية! تم إرسال تقييمك.';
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
