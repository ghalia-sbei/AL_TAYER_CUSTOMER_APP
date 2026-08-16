import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/add_favorite_driver_by_phone_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/rate_driver_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_details_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_rating_item_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/favorite_driver_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/rating_tag_model.dart';
import 'package:dartz/dartz.dart';

abstract class FavoriteDriversRepository {
  Future<Either<Failure, List<FavoriteDriverModel>>> getFavoriteDrivers();

  Future<Either<Failure, String>> addFavoriteDriverByPhone(
    AddFavoriteDriverByPhoneRequestModel request,
  );

  Future<Either<Failure, String>> removeFavoriteDriver(int driverId);

  Future<Either<Failure, DriverDetailsModel>> getDriverDetails(int driverId);

  Future<Either<Failure, List<DriverRatingItemModel>>> getDriverRatings(
    int driverId,
  );

  Future<Either<Failure, List<RatingTagModel>>> getRatingTags();

  Future<Either<Failure, String>> rateDriver(
    int driverId,
    RateDriverRequestModel request,
  );
}
