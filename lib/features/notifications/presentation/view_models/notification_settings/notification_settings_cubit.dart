import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/core/services/push_notification_service.dart';
import 'package:al_tayer_customer_app/features/notifications/data/repositories/notifications_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum NotificationSettingsStatus { initial, loading, success, failure }

class NotificationSettingsState {
  const NotificationSettingsState({
    this.status = NotificationSettingsStatus.initial,
    this.isEnabled = false,
    this.errorMessage,
    this.successMessage,
  });

  final NotificationSettingsStatus status;
  final bool isEnabled;
  final String? errorMessage;
  final String? successMessage;

  bool get isSubmitting => status == NotificationSettingsStatus.loading;

  NotificationSettingsState copyWith({
    NotificationSettingsStatus? status,
    bool? isEnabled,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return NotificationSettingsState(
      status: status ?? this.status,
      isEnabled: isEnabled ?? this.isEnabled,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }
}

class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit(
    this._repository,
    this._pushNotificationService,
    this._deviceInfoService,
    this._secureStorage,
  ) : super(const NotificationSettingsState());

  static const _enabledKey = 'notifications_enabled';

  final NotificationsRepository _repository;
  final PushNotificationService _pushNotificationService;
  final DeviceInfoService _deviceInfoService;
  final FlutterSecureStorage _secureStorage;

  Future<void> load() async {
    final stored = await _secureStorage.read(key: _enabledKey);
    if (isClosed) return;
    emit(
      state.copyWith(
        status: NotificationSettingsStatus.initial,
        isEnabled: stored == 'true',
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  Future<void> setEnabled(bool enabled) async {
    if (state.isSubmitting) return;
    if (enabled == state.isEnabled) return;

    emit(
      state.copyWith(
        status: NotificationSettingsStatus.loading,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final deviceUid = await _deviceInfoService.getDeviceUid();

    if (enabled) {
      final token = await _pushNotificationService.getFcmToken();
      if (token == null || token.trim().isEmpty) {
        emit(
          state.copyWith(
            status: NotificationSettingsStatus.failure,
            errorMessage: 'تعذر الحصول على رمز الإشعارات من الجهاز',
          ),
        );
        return;
      }

      final platform = await _deviceInfoService.getPlatform();
      final deviceName = await _deviceInfoService.getDeviceName();
      final result = await _repository.activateNotifications(
        fcmToken: token,
        deviceUid: deviceUid,
        platform: platform,
        deviceName: deviceName,
      );

      if (isClosed) return;
      final failure = result.fold((l) => l, (_) => null);
      if (failure != null) {
        emit(
          state.copyWith(
            status: NotificationSettingsStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }

      await _secureStorage.write(key: _enabledKey, value: 'true');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.success,
          isEnabled: true,
          successMessage: result.getOrElse(() => ''),
        ),
      );
      return;
    }

    final result = await _repository.disableNotifications(
      deviceUid: deviceUid,
    );

    if (isClosed) return;
    final failure = result.fold((l) => l, (_) => null);
    if (failure != null) {
      emit(
        state.copyWith(
          status: NotificationSettingsStatus.failure,
          errorMessage: failure.message,
        ),
      );
      return;
    }

    await _secureStorage.write(key: _enabledKey, value: 'false');
    if (isClosed) return;
    emit(
      state.copyWith(
        status: NotificationSettingsStatus.success,
        isEnabled: false,
        successMessage: result.getOrElse(() => ''),
      ),
    );
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
