import 'dart:async';

import 'package:al_tayer_customer_app/features/auth/data/models/requests/forget_password_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/forgot_password_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password_otp/forget_password_otp_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPasswordOtpCubit extends Cubit<ForgetPasswordOtpState> {
  ForgetPasswordOtpCubit(
    this._authRepository,
    this._forgotPasswordSessionService,
  ) : super(const ForgetPasswordOtpState());

  final AuthRepository _authRepository;
  final ForgotPasswordSessionService _forgotPasswordSessionService;

  Timer? _resendTimer;

  void initialize({
    required String countryCode,
    required String phoneNumber,
  }) {
    final resolvedPhoneNumber =
        _forgotPasswordSessionService.phoneNumber ??
        (phoneNumber.isNotEmpty ? phoneNumber : '');

    emit(
      state.copyWith(
        countryCode: countryCode,
        phoneNumber: resolvedPhoneNumber,
        clearError: true,
      ),
    );
    _startResendTimer();
  }

  void otpChanged(String value) {
    emit(state.copyWith(otp: value, clearError: true));
  }

  void resetStatus() {
    emit(state.copyWith(status: ForgetPasswordOtpStatus.initial, clearError: true));
  }

  Future<void> verifyOtp() async {
    if (state.otp.trim().length != 6) {
      emit(
        state.copyWith(
          status: ForgetPasswordOtpStatus.failure,
          errorMessage: 'يرجى إدخال رمز التحقق المكون من 6 أرقام',
        ),
      );
      return;
    }

    final phoneNumber = state.phoneNumber;
    if (phoneNumber.isEmpty) {
      emit(
        state.copyWith(
          status: ForgetPasswordOtpStatus.failure,
          errorMessage: 'رقم الهاتف غير متوفر',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: ForgetPasswordOtpStatus.loading, clearError: true),
    );

    final result = await _authRepository.verifyForgotPasswordOtp(
      VerifyOtpRequestModel(phoneNumber: phoneNumber, otp: state.otp.trim()),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ForgetPasswordOtpStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (response) {
        _forgotPasswordSessionService.saveResetToken(response.resetToken);
        emit(state.copyWith(status: ForgetPasswordOtpStatus.success));
      },
    );
  }

  Future<void> resendOtp() async {
    if (!state.canResend || state.isLoading) {
      return;
    }

    final phoneNumber = state.phoneNumber;
    if (phoneNumber.isEmpty) {
      return;
    }

    emit(
      state.copyWith(status: ForgetPasswordOtpStatus.loading, clearError: true),
    );

    final result = await _authRepository.sendForgotPasswordOtp(
      ForgetPasswordRequestModel(phoneNumber: phoneNumber),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ForgetPasswordOtpStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        emit(
          state.copyWith(
            status: ForgetPasswordOtpStatus.initial,
            resendSecondsRemaining: ForgetPasswordOtpState.resendCooldownSeconds,
            clearOtp: true,
            otpResetVersion: state.otpResetVersion + 1,
          ),
        );
        _startResendTimer();
      },
    );
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    var secondsRemaining = ForgetPasswordOtpState.resendCooldownSeconds;
    emit(state.copyWith(resendSecondsRemaining: secondsRemaining));

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }

      secondsRemaining--;
      if (secondsRemaining <= 0) {
        timer.cancel();
        emit(state.copyWith(resendSecondsRemaining: 0));
        return;
      }

      emit(state.copyWith(resendSecondsRemaining: secondsRemaining));
    });
  }

  @override
  Future<void> close() {
    _resendTimer?.cancel();
    return super.close();
  }
}
