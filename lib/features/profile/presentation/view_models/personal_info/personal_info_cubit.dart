import 'package:al_tayer_customer_app/features/profile/data/models/requests/update_profile_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/personal_info/personal_info_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonalInfoCubit extends Cubit<PersonalInfoState> {
  PersonalInfoCubit(this._profileRepository) : super(const PersonalInfoState());

  final ProfileRepository _profileRepository;

  static int? genderFromLabel(String? label) {
    switch (label?.trim()) {
      case 'ذكر':
        return 1;
      case 'أنثى':
        return 2;
      default:
        return null;
    }
  }

  static String? birthDateToApi(String displayValue) {
    final trimmed = displayValue.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final parts = trimmed.split('/');
    if (parts.length != 3) {
      return trimmed;
    }

    final day = parts[0].padLeft(2, '0');
    final month = parts[1].padLeft(2, '0');
    final year = parts[2];
    return '$year-$month-$day';
  }

  Future<void> submitProfile({
    required String firstName,
    required String lastName,
    required String genderLabel,
    required String birthDateDisplay,
    String? avatarPath,
  }) async {
    if (firstName.trim().isEmpty || lastName.trim().isEmpty) {
      emit(
        state.copyWith(
          status: PersonalInfoStatus.failure,
          errorMessage: 'يرجى إدخال الاسم الأول والأخير',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: PersonalInfoStatus.loading,
        clearError: true,
        clearSuccessMessage: true,
      ),
    );

    final result = await _profileRepository.updateProfile(
      UpdateProfileRequestModel(
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        avatarPath: avatarPath,
        gender: genderFromLabel(genderLabel),
        birthDate: birthDateToApi(birthDateDisplay),
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PersonalInfoStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (updateResult) => emit(
        state.copyWith(
          status: PersonalInfoStatus.success,
          completedAction: PersonalInfoAction.update,
          successMessage: updateResult.message,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> deleteAvatar() async {
    emit(
      state.copyWith(
        isDeletingAvatar: true,
        clearError: true,
      ),
    );

    final result = await _profileRepository.deleteAvatar();

    result.fold(
      (failure) => emit(
        state.copyWith(
          isDeletingAvatar: false,
          status: PersonalInfoStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isDeletingAvatar: false,
          status: PersonalInfoStatus.success,
          completedAction: PersonalInfoAction.deleteAvatar,
          clearError: true,
        ),
      ),
    );
  }

  void resetStatus() {
    emit(
      state.copyWith(
        status: PersonalInfoStatus.initial,
        completedAction: PersonalInfoAction.none,
        clearError: true,
        clearSuccessMessage: true,
      ),
    );
  }
}
