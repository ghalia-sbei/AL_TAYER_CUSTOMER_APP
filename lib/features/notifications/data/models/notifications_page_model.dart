import 'package:al_tayer_customer_app/features/notifications/data/models/notification_item_model.dart';

class NotificationsPageModel {
  const NotificationsPageModel({
    required this.currentPage,
    required this.perPage,
    required this.lastPage,
    required this.total,
    required this.items,
  });

  final int currentPage;
  final int perPage;
  final int lastPage;
  final int total;
  final List<NotificationItemModel> items;

  bool get isEmpty => items.isEmpty;
  bool get hasMore => currentPage < lastPage;

  factory NotificationsPageModel.fromJson(Map<String, dynamic> json) {
    final items = <NotificationItemModel>[];
    final rawItems = json['data'];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map<String, dynamic>) {
          items.add(NotificationItemModel.fromJson(item));
        } else if (item is Map) {
          items.add(
            NotificationItemModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return NotificationsPageModel(
      currentPage: _asInt(json['current_page']) ?? 1,
      perPage: _asInt(json['per_page']) ?? 20,
      lastPage: _asInt(json['last_page']) ?? 1,
      total: _asInt(json['total']) ?? items.length,
      items: items,
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
