import 'package:al_tayer_customer_app/features/auth/data/models/requests/sign_up_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up/sign_up_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit(this._authRepository) : super(const SignUpState());

  final AuthRepository _authRepository;

  void phoneNumberChanged(String value) {
    emit(state.copyWith(phoneNumber: value, clearError: true));
  }

  void termsAcceptedChanged(bool value) {
    emit(state.copyWith(termsAccepted: value, clearError: true));
  }

  Future<void> submitSignUp() async {
    if (state.phoneNumber.trim().isEmpty) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'يرجى إدخال رقم الهاتف',
        ),
      );
      return;
    }

    if (!state.termsAccepted) {
      emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: 'يرجى الموافقة على شروط الاستخدام',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SignUpStatus.loading, clearError: true));

    final result = await _authRepository.signUp(
      SignUpRequestModel(
        countryCode: state.countryCode,
        phoneNumber: state.phoneNumber.trim(),
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SignUpStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: SignUpStatus.success)),
    );
  }
}
