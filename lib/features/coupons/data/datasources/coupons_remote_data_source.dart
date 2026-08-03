import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/requests/redeem_coupon_request_model.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/responses/coupon_model.dart';
import 'package:dio/dio.dart';

abstract class CouponsRemoteDataSource {
  Future<CouponsListModel> getMyCoupons();

  Future<String> redeemCoupon(RedeemCouponRequestModel request);
}

class CouponsRemoteDataSourceImpl implements CouponsRemoteDataSource {
  CouponsRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<CouponsListModel> getMyCoupons() async {
    final response = await _dio.get(ApiEndpoints.customerCouponsMy);
    final parsed = ApiResponseModel<CouponsListModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: CouponsListModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.customerCouponsMy),
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<String> redeemCoupon(RedeemCouponRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.customerCouponsRedeem,
      data: request.toJson(),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.customerCouponsRedeem),
        message: 'استجابة غير صالحة من الخادم',
      );
    }

    final parsed = ApiResponseModel<void>.fromJson(
      body,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.customerCouponsRedeem),
        response: response,
        message: parsed.message,
      );
    }
    return parsed.message.isNotEmpty
        ? parsed.message
        : 'أضفنا الكوبون لقائمتك!';
  }
}
