import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password_otp/forget_password_otp_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPasswordOtpCubit extends Cubit<ForgetPasswordOtpState> {
  ForgetPasswordOtpCubit(this._authRepository)
      : super(const ForgetPasswordOtpState());

  // Reserved for upcoming forget-password OTP API integration.
  // ignore: unused_field
  final AuthRepository _authRepository;

  void initialize({
    required String countryCode,
    required String phoneNumber,
  }) {
    emit(
      state.copyWith(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
        clearError: true,
      ),
    );
  }

  void otpChanged(String value) {
    emit(state.copyWith(otp: value, clearError: true));
  }

  Future<void> verifyOtp() async {
    // TODO: Call _authRepository.verifyForgetPasswordOtp(
    //   VerifyOtpRequestModel(
    //     countryCode: state.countryCode,
    //     phoneNumber: state.phoneNumber,
    //     otp: state.otp,
    //   ),
    // );
  }

  Future<void> resendOtp() async {
    // TODO: Call _authRepository.resendForgetPasswordOtp(
    //   countryCode: state.countryCode,
    //   phoneNumber: state.phoneNumber,
    // );
  }
}
