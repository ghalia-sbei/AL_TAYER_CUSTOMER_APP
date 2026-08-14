import 'package:al_tayer_customer_app/features/auth/data/models/requests/check_referral_code_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/sign_up_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up_profile/sign_up_profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpProfileCubit extends Cubit<SignUpProfileState> {
  SignUpProfileCubit(this._authRepository, this._signUpSessionService)
    : super(const SignUpProfileState());

  final AuthRepository _authRepository;
  final SignUpSessionService _signUpSessionService;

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

  /// Continues signup only after required fields are valid and, when a referral
  /// code is entered, [checkReferralCode] returns success.
  Future<void> submitProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String inviteCode,
  }) async {
    final trimmedFirstName = firstName.trim();
    final trimmedLastName = lastName.trim();
    final trimmedEmail = email.trim();
    final referralCode = inviteCode.trim();

    emit(
      state.copyWith(
        firstName: trimmedFirstName,
        lastName: trimmedLastName,
        email: trimmedEmail,
        inviteCode: referralCode,
        clearError: true,
      ),
    );

    if (trimmedFirstName.isEmpty || trimmedLastName.isEmpty) {
      emit(
        state.copyWith(
          status: SignUpProfileStatus.failure,
          errorMessage: 'يرجى إدخال الاسم الأول والأخير',
        ),
      );
      return;
    }

    if (trimmedEmail.isNotEmpty && !_isValidEmail(trimmedEmail)) {
      emit(
        state.copyWith(
          status: SignUpProfileStatus.failure,
          errorMessage:
              'البريد الالكتروني المدخل لازم يكون بريد الكتروني صحيح',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: SignUpProfileStatus.loading, clearError: true),
    );

    if (referralCode.isNotEmpty) {
      final referralResult = await _authRepository.checkReferralCode(
        CheckReferralCodeRequestModel(referralCode: referralCode),
      );

      final referralFailure =
          referralResult.fold((failure) => failure, (_) => null);
      if (referralFailure != null) {
        emit(
          state.copyWith(
            status: SignUpProfileStatus.failure,
            errorMessage: referralFailure.message,
          ),
        );
        return;
      }
    }

    _signUpSessionService.saveProfile(
      firstName: trimmedFirstName,
      lastName: trimmedLastName,
      email: trimmedEmail,
      referralCode: referralCode,
      profileImagePath: state.profileImagePath,
    );

    emit(state.copyWith(status: SignUpProfileStatus.success, clearError: true));
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email);
  }
}
