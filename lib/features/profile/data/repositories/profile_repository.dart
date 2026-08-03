import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_user_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_password_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/update_profile_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/responses/update_profile_result.dart';
import 'package:dartz/dartz.dart';

abstract class ProfileRepository {
  Future<Either<Failure, AuthUserModel>> getProfile();

  Future<Either<Failure, UpdateProfileResult>> updateProfile(
    UpdateProfileRequestModel request,
  );

  Future<Either<Failure, AuthUserModel>> deleteAvatar();

  Future<Either<Failure, void>> changePassword(
    ChangePasswordRequestModel request,
  );

  Future<Either<Failure, void>> sendEmailOtp(EmailSendOtpRequestModel request);

  Future<Either<Failure, void>> verifyEmailOtp(
    EmailVerifyOtpRequestModel request,
  );

  Future<Either<Failure, void>> sendChangePhoneOtp(
    ChangePhoneSendOtpRequestModel request,
  );

  Future<Either<Failure, void>> verifyChangePhoneOtp(
    ChangePhoneVerifyOtpRequestModel request,
  );
}
