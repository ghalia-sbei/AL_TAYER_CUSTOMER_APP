import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notification_item_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notifications_page_model.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notifications_unread_count_model.dart';
import 'package:dio/dio.dart';

abstract class NotificationsRemoteDataSource {
  Future<NotificationsPageModel> listNotifications({
    required int page,
    required int perPage,
    String? type,
  });

  Future<NotificationsUnreadCountModel> getUnreadCount();

  Future<NotificationItemModel> markAsRead(int notificationId);

  Future<String> activateNotifications({
    required String fcmToken,
    required String deviceUid,
    required String platform,
    String? deviceName,
  });

  Future<String> disableNotifications({required String deviceUid});
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  NotificationsRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<NotificationsPageModel> listNotifications({
    required int page,
    required int perPage,
    String? type,
  }) async {
    final response = await _dio.get(
      ApiEndpoints.lookupsNotifications,
      queryParameters: {
        'page': page,
        'per_page': perPage,
        if (type != null && type.trim().isNotEmpty) 'type': type,
      },
    );
    final parsed = ApiResponseModel<NotificationsPageModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: NotificationsPageModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.lookupsNotifications),
        response: response,
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<NotificationsUnreadCountModel> getUnreadCount() async {
    final response = await _dio.get(ApiEndpoints.lookupsNotificationsUnreadCount);
    final parsed = ApiResponseModel<NotificationsUnreadCountModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: NotificationsUnreadCountModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(
          path: ApiEndpoints.lookupsNotificationsUnreadCount,
        ),
        response: response,
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<NotificationItemModel> markAsRead(int notificationId) async {
    final path = ApiEndpoints.lookupsNotificationRead(notificationId);
    final response = await _dio.patch(path);
    final parsed = ApiResponseModel<NotificationItemModel>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: NotificationItemModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        response: response,
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  @override
  Future<String> activateNotifications({
    required String fcmToken,
    required String deviceUid,
    required String platform,
    String? deviceName,
  }) async {
    final response = await _dio.patch(
      ApiEndpoints.authFcmToken,
      data: {
        'device_uid': deviceUid,
        'platform': platform,
        if (deviceName != null && deviceName.trim().isNotEmpty)
          'device_name': deviceName,
        'fcm_token': fcmToken,
      },
    );
    final parsed = ApiResponseModel<void>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.authFcmToken),
        response: response,
        message: parsed.message,
      );
    }
    return parsed.message;
  }

  @override
  Future<String> disableNotifications({required String deviceUid}) async {
    final response = await _dio.patch(
      ApiEndpoints.authFcmTokenDisabled,
      data: {'device_uid': deviceUid},
    );
    final parsed = ApiResponseModel<void>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(path: ApiEndpoints.authFcmTokenDisabled),
        response: response,
        message: parsed.message,
      );
    }
    return parsed.message;
  }
}
