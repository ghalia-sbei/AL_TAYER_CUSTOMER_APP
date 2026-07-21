import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/sign_up_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/sign_up_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreatePasswordCubit extends Cubit<CreatePasswordState> {
  CreatePasswordCubit(
    this._authRepository,
    this._signUpSessionService,
    this._deviceInfoService,
  ) : super(const CreatePasswordState());

  final AuthRepository _authRepository;
  final SignUpSessionService _signUpSessionService;
  final DeviceInfoService _deviceInfoService;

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
          status: CreatePasswordStatus.failure,
          errorMessage: 'يرجى إدخال كلمة المرور وتأكيدها',
        ),
      );
      return;
    }

    if (state.password != state.confirmPassword) {
      emit(
        state.copyWith(
          status: CreatePasswordStatus.failure,
          errorMessage: 'كلمتا المرور غير متطابقتين',
        ),
      );
      return;
    }

    final session = _signUpSessionService;
    final phoneNumber = session.phoneNumber;
    if (phoneNumber == null || phoneNumber.isEmpty) {
      emit(
        state.copyWith(
          status: CreatePasswordStatus.failure,
          errorMessage: 'بيانات التسجيل غير مكتملة',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: CreatePasswordStatus.loading, clearError: true),
    );

    final deviceUid = await _deviceInfoService.getDeviceUid();
    final platform = await _deviceInfoService.getPlatform();
    final deviceName = await _deviceInfoService.getDeviceName();

    final result = await _authRepository.signUp(
      SignUpRequestModel(
        firstName: session.firstName,
        lastName: session.lastName,
        phoneNumber: phoneNumber,
        deviceUid: deviceUid,
        password: state.password,
        passwordConfirmation: state.confirmPassword,
        platform: platform,
        deviceName: deviceName,
        email: session.email.isEmpty ? null : session.email,
        referralCode: session.referralCode.isEmpty ? null : session.referralCode,
        avatarPath: session.profileImagePath,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CreatePasswordStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        session.clear();
        emit(state.copyWith(status: CreatePasswordStatus.success));
      },
    );
  }
}
