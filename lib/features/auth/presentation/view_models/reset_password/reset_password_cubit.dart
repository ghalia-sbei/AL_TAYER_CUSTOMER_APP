import 'package:al_tayer_customer_app/features/auth/data/models/requests/reset_password_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/forgot_password_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(
    this._authRepository,
    this._forgotPasswordSessionService,
  ) : super(const ResetPasswordState());

  final AuthRepository _authRepository;
  final ForgotPasswordSessionService _forgotPasswordSessionService;

  void passwordChanged(String value) {
    emit(state.copyWith(password: value, clearError: true));
  }

  void confirmPasswordChanged(String value) {
    emit(state.copyWith(confirmPassword: value, clearError: true));
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void toggleConfirmPasswordVisibility() {
    emit(
      state.copyWith(
        isConfirmPasswordVisible: !state.isConfirmPasswordVisible,
      ),
    );
  }

  Future<void> submitPassword() async {
    if (state.password.trim().isEmpty || state.confirmPassword.trim().isEmpty) {
      emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          errorMessage: 'يرجى إدخال كلمة المرور وتأكيدها',
        ),
      );
      return;
    }

    if (state.password != state.confirmPassword) {
      emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          errorMessage: 'كلمتا المرور غير متطابقتين',
        ),
      );
      return;
    }

    final resetToken = _forgotPasswordSessionService.resetToken;
    if (resetToken == null || resetToken.isEmpty) {
      emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          errorMessage: 'انتهت صلاحية جلسة إعادة التعيين',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: ResetPasswordStatus.loading, clearError: true),
    );

    final result = await _authRepository.resetPassword(
      ResetPasswordRequestModel(
        resetToken: resetToken,
        password: state.password,
        passwordConfirmation: state.confirmPassword,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _forgotPasswordSessionService.clear();
        emit(state.copyWith(status: ResetPasswordStatus.success));
      },
    );
  }
}
