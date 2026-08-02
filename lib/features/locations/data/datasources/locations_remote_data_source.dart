import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/requests/create_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/requests/update_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_details_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_suggestion_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/reverse_geocode_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/saved_address_model.dart';
import 'package:dio/dio.dart';

abstract class LocationsRemoteDataSource {
  Future<List<SavedAddressModel>> getAddresses();

  Future<SavedAddressModel> createAddress(CreateAddressRequestModel request);

  Future<void> updateAddress(int id, UpdateAddressRequestModel request);

  Future<void> deleteAddress(int id);

  Future<void> setDefaultAddress(int id);

  Future<List<PlaceSuggestionModel>> searchPlaces(String query);

  Future<PlaceDetailsModel> getPlaceDetails(String placeId);

  Future<ReverseGeocodeModel> reverseGeocode({
    required double latitude,
    required double longitude,
  });
}

class LocationsRemoteDataSourceImpl implements LocationsRemoteDataSource {
  LocationsRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<List<SavedAddressModel>> getAddresses() async {
    final response = await _dio.get(ApiEndpoints.customerAddresses);
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];

    final items = <Map<String, dynamic>>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) items.add(item);
      }
    } else if (raw is Map<String, dynamic>) {
      final nested = raw['addresses'] ?? raw['items'] ?? raw['data'];
      if (nested is List) {
        for (final item in nested) {
          if (item is Map<String, dynamic>) items.add(item);
        }
      } else {
        // Single address object fallback.
        items.add(raw);
      }
    }

    return items.map(SavedAddressModel.fromJson).toList();
  }

  @override
  Future<SavedAddressModel> createAddress(
    CreateAddressRequestModel request,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.customerAddresses,
      data: request.toJson(),
    );
    final parsed = ApiResponseModel<SavedAddressModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: SavedAddressModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.customerAddresses),
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<void> updateAddress(int id, UpdateAddressRequestModel request) async {
    final response = await _dio.patch(
      ApiEndpoints.customerAddress(id),
      data: request.toJson(),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> deleteAddress(int id) async {
    final response = await _dio.delete(ApiEndpoints.customerAddress(id));
    _ensureSuccess(response.data);
  }

  @override
  Future<void> setDefaultAddress(int id) async {
    final response = await _dio.patch(
      ApiEndpoints.customerAddressDefault(id),
      data: <String, dynamic>{},
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<List<PlaceSuggestionModel>> searchPlaces(String query) async {
    final response = await _dio.get(
      ApiEndpoints.placesSearch,
      queryParameters: {'query': query},
    );
    final data = _ensureSuccessMap(response.data);
    final rawData = data['data'];
    final suggestionsRaw = rawData is Map<String, dynamic>
        ? rawData['suggestions']
        : rawData;

    final suggestions = <PlaceSuggestionModel>[];
    if (suggestionsRaw is List) {
      for (final item in suggestionsRaw) {
        if (item is Map<String, dynamic>) {
          suggestions.add(PlaceSuggestionModel.fromJson(item));
        }
      }
    }
    return suggestions;
  }

  @override
  Future<PlaceDetailsModel> getPlaceDetails(String placeId) async {
    final response = await _dio.get(ApiEndpoints.placeDetails(placeId));
    final parsed = ApiResponseModel<PlaceDetailsModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: PlaceDetailsModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.placeDetails(placeId)),
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<ReverseGeocodeModel> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.placesReverseGeocode,
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      },
    );
    final parsed = ApiResponseModel<ReverseGeocodeModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: ReverseGeocodeModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(
          path: ApiEndpoints.placesReverseGeocode,
        ),
        message: parsed.message,
      );
    }
    return parsed.data!;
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

  void _ensureSuccess(dynamic data) {
    final parsed = ApiResponseModel<void>.fromJson(
      data as Map<String, dynamic>,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: parsed.message,
      );
    }
  }
}
