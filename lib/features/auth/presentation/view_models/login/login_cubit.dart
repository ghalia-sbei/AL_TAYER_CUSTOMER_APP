import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/core/services/push_notification_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/login_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/login/login_state.dart';
import 'package:al_tayer_customer_app/features/notifications/data/repositories/notifications_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(
    this._authRepository,
    this._deviceInfoService,
    this._pushNotificationService,
    this._notificationsRepository,
    this._secureStorage,
  ) : super(const LoginState());

  static const _notificationsEnabledKey = 'notifications_enabled';

  final AuthRepository _authRepository;
  final DeviceInfoService _deviceInfoService;
  final PushNotificationService _pushNotificationService;
  final NotificationsRepository _notificationsRepository;
  final FlutterSecureStorage _secureStorage;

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
    final fcmToken = await _safeFcmToken();

    final result = await _authRepository.login(
      LoginRequestModel(
        identifier: state.identifier.trim(),
        password: state.password,
        deviceUid: deviceUid,
        platform: platform,
        deviceName: deviceName,
        fcmToken: fcmToken,
      ),
    );

    if (result.isLeft()) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: result.fold((l) => l.message, (_) => null),
        ),
      );
      return;
    }

    await _registerFcmTokenAfterAuth(
      fcmToken: fcmToken,
      deviceUid: deviceUid,
      platform: platform,
      deviceName: deviceName,
    );

    if (isClosed) return;
    emit(state.copyWith(status: LoginStatus.success));
  }

  Future<String?> _safeFcmToken() async {
    try {
      final token = await _pushNotificationService.getFcmToken();
      if (token == null || token.trim().isEmpty) return null;
      return token.trim();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[FCM] Failed to read token on login: $error');
      }
      return null;
    }
  }

  Future<void> _registerFcmTokenAfterAuth({
    required String? fcmToken,
    required String deviceUid,
    required String platform,
    required String? deviceName,
  }) async {
    if (fcmToken == null || fcmToken.isEmpty) return;

    final result = await _notificationsRepository.activateNotifications(
      fcmToken: fcmToken,
      deviceUid: deviceUid,
      platform: platform,
      deviceName: deviceName,
    );

    final failure = result.fold((l) => l, (_) => null);
    if (failure != null) {
      if (kDebugMode) {
        debugPrint(
          '[FCM] update-fcm-token failed after login: ${failure.message}',
        );
      }
      return;
    }

    await _secureStorage.write(key: _notificationsEnabledKey, value: 'true');
    if (kDebugMode) {
      debugPrint('[FCM] Token registered via /v1/auth/fcm-token');
    }
  }
}
