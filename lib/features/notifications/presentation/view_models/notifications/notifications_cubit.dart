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
    this.notificationsPage = 1,
    this.promotionsPage = 1,
    this.notificationsHasMore = true,
    this.promotionsHasMore = true,
    this.notificationsTotal = 0,
    this.promotionsTotal = 0,
    this.isLoadingMoreNotifications = false,
    this.isLoadingMorePromotions = false,
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<NotificationItemModel> notifications;
  final List<NotificationItemModel> promotions;
  /// Unread across all notification types (home badge).
  final int unreadCount;
  final int notificationsPage;
  final int promotionsPage;
  final bool notificationsHasMore;
  final bool promotionsHasMore;
  /// Total normal + system notifications (tab badge; not unread).
  final int notificationsTotal;
  /// Total promotion notifications (tab badge; not unread).
  final int promotionsTotal;
  final bool isLoadingMoreNotifications;
  final bool isLoadingMorePromotions;
  final String? errorMessage;

  bool get isLoading => status == NotificationsStatus.loading;

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<NotificationItemModel>? notifications,
    List<NotificationItemModel>? promotions,
    int? unreadCount,
    int? notificationsPage,
    int? promotionsPage,
    bool? notificationsHasMore,
    bool? promotionsHasMore,
    int? notificationsTotal,
    int? promotionsTotal,
    bool? isLoadingMoreNotifications,
    bool? isLoadingMorePromotions,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      promotions: promotions ?? this.promotions,
      unreadCount: unreadCount ?? this.unreadCount,
      notificationsPage: notificationsPage ?? this.notificationsPage,
      promotionsPage: promotionsPage ?? this.promotionsPage,
      notificationsHasMore:
          notificationsHasMore ?? this.notificationsHasMore,
      promotionsHasMore: promotionsHasMore ?? this.promotionsHasMore,
      notificationsTotal: notificationsTotal ?? this.notificationsTotal,
      promotionsTotal: promotionsTotal ?? this.promotionsTotal,
      isLoadingMoreNotifications:
          isLoadingMoreNotifications ?? this.isLoadingMoreNotifications,
      isLoadingMorePromotions:
          isLoadingMorePromotions ?? this.isLoadingMorePromotions,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationsRepository _repository;

  static const _perPage = 20;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: NotificationsStatus.loading,
        clearError: true,
        isLoadingMoreNotifications: false,
        isLoadingMorePromotions: false,
      ),
    );

    final unreadResult = await _repository.getUnreadCount();
    // Unfiltered list = normal + system (backend contract for users).
    final notificationsResult = await _repository.listNotifications(
      page: 1,
      perPage: _perPage,
    );
    final promotionsResult = await _repository.listNotifications(
      page: 1,
      perPage: _perPage,
      type: 'promotion',
    );

    String? failureMessage;
    var unread = state.unreadCount;
    var notifications = state.notifications;
    var promotions = state.promotions;
    var notificationsPage = state.notificationsPage;
    var promotionsPage = state.promotionsPage;
    var notificationsHasMore = state.notificationsHasMore;
    var promotionsHasMore = state.promotionsHasMore;
    var notificationsTotal = state.notificationsTotal;
    var promotionsTotal = state.promotionsTotal;

    unreadResult.fold(
      (failure) => failureMessage ??= failure.message,
      (data) => unread = data.unread,
    );

    notificationsResult.fold(
      (failure) => failureMessage ??= failure.message,
      (data) {
        notifications = _onlyNormalAndSystem(data.items);
        notificationsPage = data.currentPage;
        notificationsHasMore = data.hasMore;
        notificationsTotal = data.total;
      },
    );

    promotionsResult.fold(
      (failure) => failureMessage ??= failure.message,
      (data) {
        promotions = data.items.where((item) => item.isPromotion).toList();
        promotionsPage = data.currentPage;
        promotionsHasMore = data.hasMore;
        promotionsTotal = data.total;
      },
    );

    if (failureMessage != null) {
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          unreadCount: unread,
          notifications: notifications,
          promotions: promotions,
          notificationsPage: notificationsPage,
          promotionsPage: promotionsPage,
          notificationsHasMore: notificationsHasMore,
          promotionsHasMore: promotionsHasMore,
          notificationsTotal: notificationsTotal,
          promotionsTotal: promotionsTotal,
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
        notificationsPage: notificationsPage,
        promotionsPage: promotionsPage,
        notificationsHasMore: notificationsHasMore,
        promotionsHasMore: promotionsHasMore,
        notificationsTotal: notificationsTotal,
        promotionsTotal: promotionsTotal,
        clearError: true,
      ),
    );
  }

  Future<void> loadMoreNotifications() async {
    if (state.isLoading ||
        state.isLoadingMoreNotifications ||
        !state.notificationsHasMore) {
      return;
    }

    emit(state.copyWith(isLoadingMoreNotifications: true, clearError: true));

    final result = await _repository.listNotifications(
      page: state.notificationsPage + 1,
      perPage: _perPage,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingMoreNotifications: false,
          errorMessage: failure.message,
        ),
      ),
      (page) {
        if (isClosed) return;
        emit(
          state.copyWith(
            isLoadingMoreNotifications: false,
            notifications: [
              ...state.notifications,
              ..._onlyNormalAndSystem(page.items),
            ],
            notificationsPage: page.currentPage,
            notificationsHasMore: page.hasMore,
            notificationsTotal: page.total,
          ),
        );
      },
    );
  }

  Future<void> loadMorePromotions() async {
    if (state.isLoading ||
        state.isLoadingMorePromotions ||
        !state.promotionsHasMore) {
      return;
    }

    emit(state.copyWith(isLoadingMorePromotions: true, clearError: true));

    final result = await _repository.listNotifications(
      page: state.promotionsPage + 1,
      perPage: _perPage,
      type: 'promotion',
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingMorePromotions: false,
          errorMessage: failure.message,
        ),
      ),
      (page) {
        if (isClosed) return;
        emit(
          state.copyWith(
            isLoadingMorePromotions: false,
            promotions: [
              ...state.promotions,
              ...page.items.where((item) => item.isPromotion),
            ],
            promotionsPage: page.currentPage,
            promotionsHasMore: page.hasMore,
            promotionsTotal: page.total,
          ),
        );
      },
    );
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }

  Future<void> refreshUnreadCount() async {
    final result = await _repository.getUnreadCount();
    result.fold(
      (_) {},
      (data) {
        if (isClosed) return;
        emit(state.copyWith(unreadCount: data.unread));
      },
    );
  }

  void reset() {
    emit(const NotificationsState());
  }

  Future<void> markAsRead(int notificationId) async {
    final existing = _findById(notificationId);
    if (existing == null || existing.isRead) return;

    _replaceItem(
      existing.copyWith(
        isRead: true,
        readAt: DateTime.now().toIso8601String(),
      ),
      unreadDelta: -1,
    );

    final result = await _repository.markAsRead(notificationId);
    result.fold(
      (failure) {
        if (isClosed) return;
        _replaceItem(existing, unreadDelta: 1);
        emit(state.copyWith(errorMessage: failure.message));
      },
      (updated) {
        if (isClosed) return;
        _replaceItem(updated);
      },
    );

    final unreadResult = await _repository.getUnreadCount();
    unreadResult.fold(
      (_) {},
      (data) {
        if (isClosed) return;
        emit(state.copyWith(unreadCount: data.unread));
      },
    );
  }

  List<NotificationItemModel> _onlyNormalAndSystem(
    List<NotificationItemModel> items,
  ) {
    return items.where((item) => item.isNormalOrSystem).toList();
  }

  NotificationItemModel? _findById(int id) {
    for (final item in state.notifications) {
      if (item.id == id) return item;
    }
    for (final item in state.promotions) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _replaceItem(NotificationItemModel updated, {int unreadDelta = 0}) {
    final notifications = [
      for (final item in state.notifications)
        if (item.id == updated.id) updated else item,
    ];
    final promotions = [
      for (final item in state.promotions)
        if (item.id == updated.id) updated else item,
    ];

    var unreadCount = state.unreadCount + unreadDelta;
    if (unreadCount < 0) unreadCount = 0;

    emit(
      state.copyWith(
        notifications: notifications,
        promotions: promotions,
        unreadCount: unreadCount,
      ),
    );
  }
}
