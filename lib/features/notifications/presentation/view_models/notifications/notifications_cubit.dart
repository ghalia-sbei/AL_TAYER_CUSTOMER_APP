import 'package:al_tayer_customer_app/features/notifications/data/models/notification_item_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/repositories/notifications_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.notifications = const [],
    this.promotions = const [],
    this.unreadCount = 0,
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<NotificationItemModel> notifications;
  final List<NotificationItemModel> promotions;
  final int unreadCount;
  final String? errorMessage;

  bool get isLoading => status == NotificationsStatus.loading;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationItemModel>? notifications,
    List<NotificationItemModel>? promotions,
    int? unreadCount,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      promotions: promotions ?? this.promotions,
      unreadCount: unreadCount ?? this.unreadCount,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: NotificationsStatus.loading, clearError: true));

    final unreadResult = await _repository.getUnreadCount();
    final notificationsResult = await _repository.listNotifications(
      page: 1,
      perPage: 20,
    );
    final promotionsResult = await _repository.listNotifications(
      page: 1,
      perPage: 20,
      type: 'promotion',
    );

    String? failureMessage;
    var unread = state.unreadCount;
    var notifications = state.notifications;
    var promotions = state.promotions;

    unreadResult.fold(
      (failure) => failureMessage ??= failure.message,
      (data) => unread = data.unread,
    );

    notificationsResult.fold(
      (failure) => failureMessage ??= failure.message,
      (data) => notifications = data.items,
    );

    promotionsResult.fold(
      (failure) => failureMessage ??= failure.message,
      (data) => promotions = data.items,
    );

    if (failureMessage != null) {
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          unreadCount: unread,
          notifications: notifications,
          promotions: promotions,
          errorMessage: failureMessage,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: NotificationsStatus.success,
        unreadCount: unread,
        notifications: notifications,
        promotions: promotions,
        clearError: true,
      ),
    );
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
