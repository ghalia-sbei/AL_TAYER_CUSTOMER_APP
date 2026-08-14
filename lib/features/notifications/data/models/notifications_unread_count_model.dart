class NotificationsUnreadCountModel {
  const NotificationsUnreadCountModel({required this.unread});

  final int unread;

  factory NotificationsUnreadCountModel.fromJson(Map<String, dynamic> json) {
    return NotificationsUnreadCountModel(unread: _asInt(json['unread']) ?? 0);
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
