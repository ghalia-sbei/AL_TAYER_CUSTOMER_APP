import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/set_email_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email/set_email_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SetEmailCubit extends Cubit<SetEmailState> {
  SetEmailCubit(
    this._profileRepository,
    this._setEmailSessionService,
  ) : super(const SetEmailState());

  final ProfileRepository _profileRepository;
  final SetEmailSessionService _setEmailSessionService;

  void emailChanged(String value) {
    emit(state.copyWith(email: value, clearError: true));
  }

  Future<void> sendOtp() async {
    final email = state.email.trim();
    if (email.isEmpty) {
      emit(
        state.copyWith(
          status: SetEmailStatus.failure,
          errorMessage: 'يرجى إدخال البريد الإلكتروني',
        ),
      );
      return;
    }

    emit(state.copyWith(status: SetEmailStatus.loading, clearError: true));

    final result = await _profileRepository.sendEmailOtp(
      EmailSendOtpRequestModel(email: email),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SetEmailStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _setEmailSessionService.saveEmail(email);
        emit(state.copyWith(status: SetEmailStatus.success));
      },
    );
  }

  void resetStatus() {
    emit(state.copyWith(status: SetEmailStatus.initial, clearError: true));
  }
}
