import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notification_item_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notifications_page_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notifications_unread_count_model.dart';
import 'package:dartz/dartz.dart';

abstract class NotificationsRepository {
  Future<Either<Failure, NotificationsPageModel>> listNotifications({
    required int page,
    required int perPage,
    String? type,
  });

  Future<Either<Failure, NotificationsUnreadCountModel>> getUnreadCount();

  Future<Either<Failure, NotificationItemModel>> markAsRead(int notificationId);

  Future<Either<Failure, String>> activateNotifications({
    required String fcmToken,
    required String deviceUid,
    required String platform,
    String? deviceName,
  });

  Future<Either<Failure, String>> disableNotifications({
    required String deviceUid,
  });
}
