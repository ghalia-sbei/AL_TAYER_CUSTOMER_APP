import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/requests/create_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/requests/update_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_details_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_suggestion_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/reverse_geocode_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/saved_address_model.dart';
import 'package:dartz/dartz.dart';

abstract class LocationsRepository {
  Future<Either<Failure, List<SavedAddressModel>>> getAddresses();

  Future<Either<Failure, SavedAddressModel>> createAddress(
    CreateAddressRequestModel request,
  );

  Future<Either<Failure, void>> updateAddress(
    int id,
    UpdateAddressRequestModel request,
  );

  Future<Either<Failure, void>> deleteAddress(int id);

  Future<Either<Failure, void>> setDefaultAddress(int id);

  Future<Either<Failure, List<PlaceSuggestionModel>>> searchPlaces(
    String query,
  );

  Future<Either<Failure, PlaceDetailsModel>> getPlaceDetails(String placeId);

  Future<Either<Failure, ReverseGeocodeModel>> reverseGeocode({
    required double latitude,
    required double longitude,
  });
}
