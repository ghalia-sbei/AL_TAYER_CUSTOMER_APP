import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/core/services/push_notification_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/models/requests/sign_up_request_model.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/sign_up_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_state.dart';
import 'package:al_tayer_customer_app/features/notifications/data/repositories/notifications_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CreatePasswordCubit extends Cubit<CreatePasswordState> {
  CreatePasswordCubit(
    this._authRepository,
    this._signUpSessionService,
    this._deviceInfoService,
    this._pushNotificationService,
    this._notificationsRepository,
    this._secureStorage,
  ) : super(const CreatePasswordState());

  static const _notificationsEnabledKey = 'notifications_enabled';

  final AuthRepository _authRepository;
  final SignUpSessionService _signUpSessionService;
  final DeviceInfoService _deviceInfoService;
  final PushNotificationService _pushNotificationService;
  final NotificationsRepository _notificationsRepository;
  final FlutterSecureStorage _secureStorage;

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
    final fcmToken = await _safeFcmToken();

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
        fcmToken: fcmToken,
        email: session.email.isEmpty ? null : session.email,
        referralCode: session.referralCode.isEmpty ? null : session.referralCode,
        avatarPath: session.profileImagePath,
      ),
    );

    if (result.isLeft()) {
      emit(
        state.copyWith(
          status: CreatePasswordStatus.failure,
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
    session.clear();
    emit(state.copyWith(status: CreatePasswordStatus.success));
  }

  Future<String?> _safeFcmToken() async {
    try {
      final token = await _pushNotificationService.getFcmToken();
      if (token == null || token.trim().isEmpty) return null;
      return token.trim();
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[FCM] Failed to read token on signup: $error');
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
          '[FCM] update-fcm-token failed after signup: ${failure.message}',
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
