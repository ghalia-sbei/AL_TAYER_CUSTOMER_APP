import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/otp_verification/otp_verification_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OtpVerificationCubit extends Cubit<OtpVerificationState> {
  OtpVerificationCubit(this._authRepository) : super(const OtpVerificationState());

  // Reserved for upcoming verify/resend OTP API integration.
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
    // TODO: Call _authRepository.verifyOtp(
    //   VerifyOtpRequestModel(
    //     countryCode: state.countryCode,
    //     phoneNumber: state.phoneNumber,
    //     otp: state.otp,
    //   ),
    // );
  }

  Future<void> resendOtp() async {
    // TODO: Call _authRepository.resendOtp(
    //   countryCode: state.countryCode,
    //   phoneNumber: state.phoneNumber,
    // );
  }
}
