import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/login_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/login/login_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._authRepository, this._deviceInfoService)
    : super(const LoginState());

  final AuthRepository _authRepository;
  final DeviceInfoService _deviceInfoService;

  void identifierChanged(String value) {
    emit(state.copyWith(identifier: value, clearError: true));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value, clearError: true));
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  Future<void> submitLogin() async {
    if (state.identifier.trim().isEmpty || state.password.trim().isEmpty) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: 'يرجى إدخال البريد الإلكتروني أو رقم الهاتف وكلمة المرور',
        ),
      );
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading, clearError: true));

    final deviceUid = await _deviceInfoService.getDeviceUid();
    final platform = await _deviceInfoService.getPlatform();
    final deviceName = await _deviceInfoService.getDeviceName();

    final result = await _authRepository.login(
      LoginRequestModel(
        identifier: state.identifier.trim(),
        password: state.password,
        deviceUid: deviceUid,
        platform: platform,
        deviceName: deviceName,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: LoginStatus.success)),
    );
  }
}
