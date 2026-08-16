import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notification_item_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notifications_page_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notifications_unread_count_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/repositories/notifications_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._remoteDataSource);

  final NotificationsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, NotificationsPageModel>> listNotifications({
    required int page,
    required int perPage,
    String? type,
  }) {
    return _run(
      () => _remoteDataSource.listNotifications(
        page: page,
        perPage: perPage,
        type: type,
      ),
    );
  }

  @override
  Future<Either<Failure, NotificationsUnreadCountModel>> getUnreadCount() {
    return _run(() => _remoteDataSource.getUnreadCount());
  }

  @override
  Future<Either<Failure, NotificationItemModel>> markAsRead(
    int notificationId,
  ) {
    return _run(() => _remoteDataSource.markAsRead(notificationId));
  }

  @override
  Future<Either<Failure, String>> activateNotifications({
    required String fcmToken,
    required String deviceUid,
    required String platform,
    String? deviceName,
  }) {
    return _run(
      () => _remoteDataSource.activateNotifications(
        fcmToken: fcmToken,
        deviceUid: deviceUid,
        platform: platform,
        deviceName: deviceName,
      ),
    );
  }

  @override
  Future<Either<Failure, String>> disableNotifications({
    required String deviceUid,
  }) {
    return _run(
      () => _remoteDataSource.disableNotifications(deviceUid: deviceUid),
    );
  }

  Future<Either<Failure, T>> _run<T>(Future<T> Function() request) async {
    try {
      return Right(await request());
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Failure _mapDioError(DioException error) {
    final responseData = error.response?.data;
    final apiMessage = ApiErrorParser.extractMessage(responseData);
    final message = apiMessage ??
        (error.type == DioExceptionType.badResponse
            ? 'حدث خطأ غير متوقع'
            : error.message) ??
        'حدث خطأ غير متوقع';

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      if (kDebugMode && message.isNotEmpty) {
        return NetworkFailure('تعذر الاتصال بالخادم: $message');
      }
      return const NetworkFailure();
    }

    if (error.response?.statusCode == 422) {
      return ValidationFailure(message);
    }

    return ServerFailure(message);
  }
}
