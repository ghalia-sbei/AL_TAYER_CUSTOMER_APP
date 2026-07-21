import 'package:al_tayer_customer_app/core/utils/phone_number_utils.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/sign_up_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up/sign_up_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit(this._authRepository, this._signUpSessionService)
    : super(const SignUpState());

  final AuthRepository _authRepository;
  final SignUpSessionService _signUpSessionService;

  void phoneNumberChanged(String value) {
    emit(state.copyWith(phoneNumber: value, clearError: true));
  }

  void termsAcceptedChanged(bool value) {
    emit(state.copyWith(termsAccepted: value, clearError: true));
  }

  String get fullPhoneNumber => PhoneNumberUtils.toE164(
    countryCode: state.countryCode,
    nationalNumber: state.phoneNumber,
  );

  void resetStatus() {
    emit(state.copyWith(status: SignUpStatus.initial, clearError: true));
  }

  bool validateInputs() {
    if (state.phoneNumber.trim().isEmpty) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'يرجى إدخال رقم الهاتف',
        ),
      );
      return false;
    }

    if (!state.termsAccepted) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'يرجى الموافقة على شروط الاستخدام',
        ),
      );
      return false;
    }

    return true;
  }

  Future<void> sendOtp() async {
    if (!validateInputs()) {
      return;
    }

    emit(state.copyWith(status: SignUpStatus.loading, clearError: true));

    final phoneNumber = fullPhoneNumber;
    final result = await _authRepository.sendOtp(
      SendOtpRequestModel(
        phoneNumber: phoneNumber,
        termsAccepted: state.termsAccepted,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _signUpSessionService.savePhoneSession(
          phoneNumber: phoneNumber,
          termsAccepted: state.termsAccepted,
        );
        emit(state.copyWith(status: SignUpStatus.success));
      },
    );
  }
}
