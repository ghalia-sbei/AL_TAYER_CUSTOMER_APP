import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/referral/data/models/responses/referral_info_model.dart';
import 'package:dio/dio.dart';

abstract class ReferralRemoteDataSource {
  Future<ReferralInfoModel> getReferralInfo();
}

class ReferralRemoteDataSourceImpl implements ReferralRemoteDataSource {
  ReferralRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<ReferralInfoModel> getReferralInfo() async {
    final response = await _dio.get(ApiEndpoints.customerReferral);
    final parsed = ApiResponseModel<ReferralInfoModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: ReferralInfoModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.customerReferral),
        message: parsed.message,
      );
    }
    return parsed.data!;
  }
}
