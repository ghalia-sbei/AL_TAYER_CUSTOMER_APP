import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_user_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_password_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/update_profile_request_model.dart';
import 'package:dio/dio.dart';

abstract class ProfileRemoteDataSource {
  Future<AuthUserModel> getProfile();

  Future<AuthUserModel> updateProfile(UpdateProfileRequestModel request);

  Future<AuthUserModel> deleteAvatar();

  Future<void> changePassword(ChangePasswordRequestModel request);

  Future<void> sendEmailOtp(EmailSendOtpRequestModel request);

  Future<void> verifyEmailOtp(EmailVerifyOtpRequestModel request);

  Future<void> sendChangePhoneOtp(ChangePhoneSendOtpRequestModel request);

  Future<void> verifyChangePhoneOtp(ChangePhoneVerifyOtpRequestModel request);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<AuthUserModel> getProfile() async {
    final response = await _dio.get(ApiEndpoints.customerProfile);
    return _parseProfileResponse(response.data);
  }

  @override
  Future<AuthUserModel> updateProfile(UpdateProfileRequestModel request) async {
    final formMap = <String, dynamic>{
      'first_name': request.firstName,
      'last_name': request.lastName,
      if (request.gender != null) 'gender': request.gender,
      if (request.birthDate != null && request.birthDate!.isNotEmpty)
        'birth_date': request.birthDate,
      if (request.hasAvatarFile)
        'avatar': await MultipartFile.fromFile(request.avatarPath!),
    };

    final response = await _dio.post(
      ApiEndpoints.customerProfile,
      data: FormData.fromMap(formMap),
      options: Options(contentType: 'multipart/form-data'),
    );

    return _parseProfileResponse(response.data);
  }

  @override
  Future<AuthUserModel> deleteAvatar() async {
    final response = await _dio.delete(ApiEndpoints.customerProfileAvatar);
    return _parseProfileResponse(response.data);
  }

  @override
  Future<void> changePassword(ChangePasswordRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.changePassword,
      data: request.toJson(),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> sendEmailOtp(EmailSendOtpRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.emailSendOtp,
      data: request.toJson(),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> verifyEmailOtp(EmailVerifyOtpRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.emailVerifyOtp,
      data: request.toJson(),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> sendChangePhoneOtp(ChangePhoneSendOtpRequestModel request) async {
    final response = await _dio.post(
      ApiEndpoints.changePhoneSendOtp,
      data: request.toJson(),
    );
    _ensureSuccess(response.data);
  }

  @override
  Future<void> verifyChangePhoneOtp(
    ChangePhoneVerifyOtpRequestModel request,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.changePhoneVerifyOtp,
      data: request.toJson(),
    );
    _ensureSuccess(response.data);
  }

  AuthUserModel _parseProfileResponse(dynamic data) {
    final parsed = ApiResponseModel<AuthUserModel>.fromJson(
      data as Map<String, dynamic>,
      fromJsonT: AuthUserModel.fromJson,
    );

    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: parsed.message,
      );
    }

    return parsed.data!;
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
