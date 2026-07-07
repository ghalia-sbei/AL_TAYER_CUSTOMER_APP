import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up_profile/sign_up_profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpProfileCubit extends Cubit<SignUpProfileState> {
  SignUpProfileCubit(this._authRepository) : super(const SignUpProfileState());

  // Reserved for upcoming complete sign-up API integration.
  // ignore: unused_field
  final AuthRepository _authRepository;

  void firstNameChanged(String value) {
    emit(state.copyWith(firstName: value, clearError: true));
  }

  void lastNameChanged(String value) {
    emit(state.copyWith(lastName: value, clearError: true));
  }

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearError: true));
  }

  void inviteCodeChanged(String value) {
    emit(state.copyWith(inviteCode: value, clearError: true));
  }

  void profileImageSelected(String? path) {
    emit(
      state.copyWith(
        profileImagePath: path,
        clearProfileImage: path == null,
        clearError: true,
      ),
    );
  }

  Future<void> submitProfile() async {
    // TODO: Call _authRepository.completeSignUp(
    //   CompleteSignUpRequestModel(
    //     firstName: state.firstName.trim(),
    //     lastName: state.lastName.trim(),
    //     email: state.email.trim(),
    //     inviteCode: state.inviteCode.trim(),
    //     profileImagePath: state.profileImagePath,
    //   ),
    // );
  }
}
