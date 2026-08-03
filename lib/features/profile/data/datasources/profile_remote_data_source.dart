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
import 'package:al_tayer_customer_app/features/profile/data/models/responses/update_profile_result.dart';
import 'package:dio/dio.dart';

abstract class ProfileRemoteDataSource {
  Future<AuthUserModel> getProfile();

  Future<UpdateProfileResult> updateProfile(UpdateProfileRequestModel request);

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
    return _parseRequiredProfile(response.data);
  }

  @override
  Future<UpdateProfileResult> updateProfile(
    UpdateProfileRequestModel request,
  ) async {
    final formMap = <String, dynamic>{
      'first_name': request.firstName,
      'last_name': request.lastName,
      if (request.gender != null) 'gender': request.gender,
      if (request.birthDate != null && request.birthDate!.isNotEmpty)
        'birth_date': request.birthDate,
      if (request.hasAvatarFile)
        'avatar': await MultipartFile.fromFile(request.avatarPath!),
    };

    // Do not set Content-Type manually — Dio must add the multipart boundary.
    final response = await _dio.post(
      ApiEndpoints.customerProfile,
      data: FormData.fromMap(formMap),
    );

    final parsed = _parseApiResponse(response.data);
    return UpdateProfileResult(
      message: parsed.message.isNotEmpty
          ? parsed.message
          : 'تم تحديث ملفك الشخصي بنجاح.',
      user: parsed.data,
    );
  }

  @override
  Future<AuthUserModel> deleteAvatar() async {
    final response = await _dio.delete(ApiEndpoints.customerProfileAvatar);
    final parsed = _parseApiResponse(response.data);
    if (parsed.data != null) {
      return parsed.data!;
    }
    // DELETE may also return data: null — caller merges into session.
    return const AuthUserModel(
      firstName: '',
      lastName: '',
      avatar: '',
      referralCode: '',
    );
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

  AuthUserModel _parseRequiredProfile(dynamic data) {
    final parsed = _parseApiResponse(data);
    if (parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: 'حدث خطأ غير متوقع',
      );
    }
    return parsed.data!;
  }

  ApiResponseModel<AuthUserModel> _parseApiResponse(dynamic data) {
    if (data is! Map) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: 'حدث خطأ غير متوقع',
      );
    }

    final parsed = ApiResponseModel<AuthUserModel>.fromJson(
      Map<String, dynamic>.from(data),
      fromJsonT: AuthUserModel.fromJson,
    );

    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: parsed.message.isNotEmpty
            ? parsed.message
            : 'حدث خطأ غير متوقع',
      );
    }

    return parsed;
  }

  void _ensureSuccess(dynamic data) {
    if (data is! Map) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: 'حدث خطأ غير متوقع',
      );
    }

    final parsed = ApiResponseModel<void>.fromJson(
      Map<String, dynamic>.from(data),
      fromJsonT: (_) {},
    );

    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: parsed.message.isNotEmpty
            ? parsed.message
            : 'حدث خطأ غير متوقع',
      );
    }
  }
}
