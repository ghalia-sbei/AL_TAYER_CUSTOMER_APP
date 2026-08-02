import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/locations/data/datasources/locations_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/requests/create_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/requests/update_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_details_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_suggestion_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/reverse_geocode_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/saved_address_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/repositories/locations_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LocationsRepositoryImpl implements LocationsRepository {
  LocationsRepositoryImpl(this._remoteDataSource);

  final LocationsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, List<SavedAddressModel>>> getAddresses() {
    return _run(() => _remoteDataSource.getAddresses());
  }

  @override
  Future<Either<Failure, SavedAddressModel>> createAddress(
    CreateAddressRequestModel request,
  ) {
    return _run(() => _remoteDataSource.createAddress(request));
  }

  @override
  Future<Either<Failure, void>> updateAddress(
    int id,
    UpdateAddressRequestModel request,
  ) {
    return _run(() => _remoteDataSource.updateAddress(id, request));
  }

  @override
  Future<Either<Failure, void>> deleteAddress(int id) {
    return _run(() => _remoteDataSource.deleteAddress(id));
  }

  @override
  Future<Either<Failure, void>> setDefaultAddress(int id) {
    return _run(() => _remoteDataSource.setDefaultAddress(id));
  }

  @override
  Future<Either<Failure, List<PlaceSuggestionModel>>> searchPlaces(
    String query,
  ) {
    return _run(() => _remoteDataSource.searchPlaces(query));
  }

  @override
  Future<Either<Failure, PlaceDetailsModel>> getPlaceDetails(String placeId) {
    return _run(() => _remoteDataSource.getPlaceDetails(placeId));
  }

  @override
  Future<Either<Failure, ReverseGeocodeModel>> reverseGeocode({
    required double latitude,
    required double longitude,
  }) {
    return _run(
      () => _remoteDataSource.reverseGeocode(
        latitude: latitude,
        longitude: longitude,
      ),
    );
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
