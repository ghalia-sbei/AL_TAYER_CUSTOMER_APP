import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/login_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/sign_up_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_response_model.dart';
import 'package:dio/dio.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> login(LoginRequestModel request);

  Future<AuthResponseModel> signUp(SignUpRequestModel request);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<AuthResponseModel> login(LoginRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.login,
      data: request.toJson(),
    );
    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AuthResponseModel> signUp(SignUpRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.signUp,
      data: request.toJson(),
    );
    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }
}
