import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_password_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_password/change_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._profileRepository) : super(const ChangePasswordState());

  final ProfileRepository _profileRepository;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (currentPassword.trim().isEmpty ||
        newPassword.trim().isEmpty ||
        confirmPassword.trim().isEmpty) {
      emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          errorMessage: 'يرجى تعبئة جميع الحقول',
        ),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          errorMessage: 'كلمتا المرور غير متطابقتين',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ChangePasswordStatus.loading,
        clearError: true,
      ),
    );

    final result = await _profileRepository.changePassword(
      ChangePasswordRequestModel(
        currentPassword: currentPassword,
        password: newPassword,
        passwordConfirmation: confirmPassword,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: ChangePasswordStatus.success,
          clearError: true,
        ),
      ),
    );
  }

  void resetStatus() {
    emit(
      state.copyWith(
        status: ChangePasswordStatus.initial,
        clearError: true,
      ),
    );
  }
}
