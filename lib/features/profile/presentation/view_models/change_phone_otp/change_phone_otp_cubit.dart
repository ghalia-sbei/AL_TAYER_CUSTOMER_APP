import 'dart:async';

import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_verify_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/change_phone_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone_otp/change_phone_otp_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePhoneOtpCubit extends Cubit<ChangePhoneOtpState> {
  ChangePhoneOtpCubit(
    this._profileRepository,
    this._changePhoneSessionService,
    this._authSessionService,
  ) : super(const ChangePhoneOtpState());

  final ProfileRepository _profileRepository;
  final ChangePhoneSessionService _changePhoneSessionService;
  final AuthSessionService _authSessionService;

  Timer? _resendTimer;

  void initialize() {
    final phoneNumber = _changePhoneSessionService.newPhoneNumber ?? '';
    emit(state.copyWith(phoneNumber: phoneNumber, clearError: true));
    _startResendTimer();
  }

  void otpChanged(String value) {
    emit(state.copyWith(otp: value, clearError: true));
  }

  void resetStatus() {
    emit(
      state.copyWith(status: ChangePhoneOtpStatus.initial, clearError: true),
    );
  }

  Future<void> verifyOtp() async {
    if (state.otp.trim().length != 6) {
      emit(
        state.copyWith(
          status: ChangePhoneOtpStatus.failure,
          errorMessage: 'يرجى إدخال رمز التحقق المكون من 6 أرقام',
        ),
      );
      return;
    }

    final phoneNumber = state.phoneNumber;
    if (phoneNumber.isEmpty) {
      emit(
        state.copyWith(
          status: ChangePhoneOtpStatus.failure,
          errorMessage: 'رقم الهاتف غير متوفر',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: ChangePhoneOtpStatus.loading, clearError: true),
    );

    final result = await _profileRepository.verifyChangePhoneOtp(
      ChangePhoneVerifyOtpRequestModel(
        newPhoneNumber: phoneNumber,
        otp: state.otp.trim(),
      ),
    );

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(
        state.copyWith(
          status: ChangePhoneOtpStatus.failure,
          errorMessage: failure.message,
        ),
      );
      return;
    }

    // Verify response has data: null — phone is not on GET profile, so update
    // the session locally with the verified number.
    final currentUser = _authSessionService.currentUser;
    if (currentUser != null) {
      await _authSessionService.updateUser(
        currentUser.copyWith(phoneNumber: phoneNumber),
      );
    }
    _changePhoneSessionService.clear();
    emit(state.copyWith(status: ChangePhoneOtpStatus.success));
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
      state.copyWith(status: ChangePhoneOtpStatus.loading, clearError: true),
    );

    final result = await _profileRepository.sendChangePhoneOtp(
      ChangePhoneSendOtpRequestModel(newPhoneNumber: phoneNumber),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ChangePhoneOtpStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        emit(
          state.copyWith(
            status: ChangePhoneOtpStatus.initial,
            resendSecondsRemaining: ChangePhoneOtpState.resendCooldownSeconds,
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
    var secondsRemaining = ChangePhoneOtpState.resendCooldownSeconds;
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
