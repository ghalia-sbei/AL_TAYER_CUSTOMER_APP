import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreatePasswordCubit extends Cubit<CreatePasswordState> {
  CreatePasswordCubit(this._authRepository) : super(const CreatePasswordState());

  // Reserved for upcoming create-password API integration.
  // ignore: unused_field
  final AuthRepository _authRepository;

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
    // TODO: Call _authRepository.createPassword(
    //   CreatePasswordRequestModel(
    //     password: state.password,
    //     confirmPassword: state.confirmPassword,
    //   ),
    // );
  }
}
