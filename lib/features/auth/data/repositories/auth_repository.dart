import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/check_referral_code_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/forget_password_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/login_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/refresh_token_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/reset_password_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/sign_up_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/auth_response_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/responses/forgot_password_verify_otp_response_model.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRepository {
  Future<Either<Failure, void>> sendOtp(SendOtpRequestModel request);

  Future<Either<Failure, void>> verifyOtp(VerifyOtpRequestModel request);

  Future<Either<Failure, AuthResponseModel>> signUp(SignUpRequestModel request);

  Future<Either<Failure, void>> checkReferralCode(
    CheckReferralCodeRequestModel request,
  );

  Future<Either<Failure, AuthResponseModel>> login(LoginRequestModel request);

  Future<Either<Failure, AuthResponseModel>> refreshToken(
    RefreshTokenRequestModel request,
  );

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, void>> logoutAll();

  Future<Either<Failure, void>> sendForgotPasswordOtp(
    ForgetPasswordRequestModel request,
  );

  Future<Either<Failure, ForgotPasswordVerifyOtpResponseModel>>
  verifyForgotPasswordOtp(VerifyOtpRequestModel request);

  Future<Either<Failure, void>> resetPassword(
    ResetPasswordRequestModel request,
  );
}
