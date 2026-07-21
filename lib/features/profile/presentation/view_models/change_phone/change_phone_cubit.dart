import 'package:al_tayer_customer_app/core/utils/phone_number_utils.dart';
import 'package:al_tayer_customer_app/features/profile/data/models/requests/change_phone_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/change_phone_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone/change_phone_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePhoneCubit extends Cubit<ChangePhoneState> {
  ChangePhoneCubit(
    this._profileRepository,
    this._changePhoneSessionService,
  ) : super(const ChangePhoneState());

  final ProfileRepository _profileRepository;
  final ChangePhoneSessionService _changePhoneSessionService;

  void phoneNumberChanged(String value) {
    emit(state.copyWith(phoneNumber: value, clearError: true));
  }

  String get fullPhoneNumber => PhoneNumberUtils.toE164(
        countryCode: state.countryCode,
        nationalNumber: state.phoneNumber,
      );

  Future<void> sendOtp() async {
    if (state.phoneNumber.trim().isEmpty) {
      emit(
        state.copyWith(
          status: ChangePhoneStatus.failure,
          errorMessage: 'يرجى إدخال رقم الهاتف',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: ChangePhoneStatus.loading, clearError: true),
    );

    final phoneNumber = fullPhoneNumber;
    final result = await _profileRepository.sendChangePhoneOtp(
      ChangePhoneSendOtpRequestModel(newPhoneNumber: phoneNumber),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ChangePhoneStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _changePhoneSessionService.saveNewPhoneNumber(phoneNumber);
        emit(state.copyWith(status: ChangePhoneStatus.success));
      },
    );
  }

  void resetStatus() {
    emit(
      state.copyWith(status: ChangePhoneStatus.initial, clearError: true),
    );
  }
}
