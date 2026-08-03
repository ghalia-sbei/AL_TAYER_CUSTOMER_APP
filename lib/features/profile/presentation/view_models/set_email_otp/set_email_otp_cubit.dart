import 'dart:async';

import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/set_email_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email_otp/set_email_otp_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SetEmailOtpCubit extends Cubit<SetEmailOtpState> {
  SetEmailOtpCubit(
    this._profileRepository,
    this._setEmailSessionService,
    this._authSessionService,
  ) : super(const SetEmailOtpState());

  final ProfileRepository _profileRepository;
  final SetEmailSessionService _setEmailSessionService;
  final AuthSessionService _authSessionService;

  Timer? _resendTimer;

  void initialize() {
    final email = _setEmailSessionService.email ?? '';
    emit(state.copyWith(email: email, clearError: true));
    _startResendTimer();
  }

  void otpChanged(String value) {
    emit(state.copyWith(otp: value, clearError: true));
  }

  void resetStatus() {
    emit(state.copyWith(status: SetEmailOtpStatus.initial, clearError: true));
  }

  Future<void> verifyOtp() async {
    if (state.otp.trim().length != 6) {
      emit(
        state.copyWith(
          status: SetEmailOtpStatus.failure,
          errorMessage: 'يرجى إدخال رمز التحقق المكون من 6 أرقام',
        ),
      );
      return;
    }

    final email = state.email;
    if (email.isEmpty) {
      emit(
        state.copyWith(
          status: SetEmailOtpStatus.failure,
          errorMessage: 'البريد الإلكتروني غير متوفر',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SetEmailOtpStatus.loading, clearError: true));

    final result = await _profileRepository.verifyEmailOtp(
      EmailVerifyOtpRequestModel(email: email, otp: state.otp.trim()),
    );

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(
        state.copyWith(
          status: SetEmailOtpStatus.failure,
          errorMessage: failure.message,
        ),
      );
      return;
    }

    // Verify response has data: null — apply the verified email to the session.
    final currentUser = _authSessionService.currentUser;
    if (currentUser != null) {
      await _authSessionService.updateUser(
        currentUser.copyWith(email: email, isEmailVerified: true),
      );
    }
    _setEmailSessionService.clear();
    emit(state.copyWith(status: SetEmailOtpStatus.success));
  }

  Future<void> resendOtp() async {
    if (!state.canResend || state.isLoading) {
      return;
    }

    final email = state.email;
    if (email.isEmpty) {
      return;
    }

    emit(state.copyWith(status: SetEmailOtpStatus.loading, clearError: true));

    final result = await _profileRepository.sendEmailOtp(
      EmailSendOtpRequestModel(email: email),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SetEmailOtpStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        emit(
          state.copyWith(
            status: SetEmailOtpStatus.initial,
            resendSecondsRemaining: SetEmailOtpState.resendCooldownSeconds,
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
    var secondsRemaining = SetEmailOtpState.resendCooldownSeconds;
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
