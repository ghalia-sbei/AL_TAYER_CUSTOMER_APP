import 'package:al_tayer_customer_app/core/utils/phone_number_utils.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/forget_password_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/forgot_password_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password/forget_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  ForgetPasswordCubit(
    this._authRepository,
    this._forgotPasswordSessionService,
  ) : super(const ForgetPasswordState());

  final AuthRepository _authRepository;
  final ForgotPasswordSessionService _forgotPasswordSessionService;

  void phoneNumberChanged(String value) {
    emit(state.copyWith(phoneNumber: value, clearError: true));
  }

  String get fullPhoneNumber => PhoneNumberUtils.toE164(
        countryCode: state.countryCode,
        nationalNumber: state.phoneNumber,
      );

  void resetStatus() {
    emit(state.copyWith(status: ForgetPasswordStatus.initial, clearError: true));
  }

  Future<void> submitPhone() async {
    if (state.phoneNumber.trim().isEmpty) {
      emit(
        state.copyWith(
          status: ForgetPasswordStatus.failure,
          errorMessage: 'يرجى إدخال رقم الهاتف',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: ForgetPasswordStatus.loading, clearError: true),
    );

    final phoneNumber = fullPhoneNumber;
    final result = await _authRepository.sendForgotPasswordOtp(
      ForgetPasswordRequestModel(phoneNumber: phoneNumber),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ForgetPasswordStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _forgotPasswordSessionService.savePhoneSession(phoneNumber);
        emit(state.copyWith(status: ForgetPasswordStatus.success));
      },
    );
  }
}
