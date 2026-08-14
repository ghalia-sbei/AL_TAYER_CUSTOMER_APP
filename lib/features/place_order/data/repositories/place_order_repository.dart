import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/cargo_category_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/coupon_validation_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/handling_instruction_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/lookup_band_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/pricing_estimate_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_service_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_type_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class PlaceOrderRepository {
  Future<Either<Failure, List<VehicleTypeModel>>> getVehicleTypes();
  Future<Either<Failure, List<VehicleServiceModel>>> getVehicleServices(
      int vehicleTypeId);
  Future<Either<Failure, List<CargoCategoryModel>>> getCargoCategories();
  Future<Either<Failure, List<HandlingInstructionModel>>>
      getHandlingInstructions();
  Future<Either<Failure, List<LookupBandModel>>> getDeclaredValueBands();
  Future<Either<Failure, List<LookupBandModel>>> getWeightBands();
  Future<Either<Failure, PricingEstimateModel>> getEstimate(
      Map<String, dynamic> body);
  Future<Either<Failure, CouponValidationModel>> validateCoupon({
    required String code,
    required double subtotal,
  });
  Future<Either<Failure, OrderModel>> createOrder(FormData formData);
}
