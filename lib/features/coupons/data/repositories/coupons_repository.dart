import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/requests/redeem_coupon_request_model.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/responses/coupon_model.dart';
import 'package:dartz/dartz.dart';

abstract class CouponsRepository {
  Future<Either<Failure, CouponsListModel>> getMyCoupons();

  Future<Either<Failure, String>> redeemCoupon(RedeemCouponRequestModel request);
}
