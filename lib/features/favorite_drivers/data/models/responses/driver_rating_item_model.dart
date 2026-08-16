class DriverRatingItemModel {
  const DriverRatingItemModel({
    required this.id,
    required this.rating,
    required this.reviewerName,
    this.comment,
    this.reviewerAvatarUrl,
    this.createdAt,
    this.tags = const [],
  });

  final int id;
  final double rating;
  final String reviewerName;
  final String? comment;
  final String? reviewerAvatarUrl;
  final String? createdAt;
  final List<String> tags;

  String get dateLabel {
    final raw = createdAt?.trim();
    if (raw == null || raw.isEmpty) return '';

    // API format: "2026-08-01 02:43 AM"
    final datePart = raw.split(' ').first;
    final parts = datePart.split('-');
    if (parts.length == 3) {
      final year = parts[0];
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (month != null && day != null) {
        return '$day/$month/$year';
      }
    }

    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }

  factory DriverRatingItemModel.fromJson(Map<String, dynamic> json) {
    final tagsRaw = json['tags'];
    final tags = <String>[];
    if (tagsRaw is List) {
      for (final tag in tagsRaw) {
        if (tag is String && tag.trim().isNotEmpty) {
          tags.add(tag.trim());
        } else if (tag is Map) {
          final map = Map<String, dynamic>.from(tag);
          final name = (map['name'] as String?)?.trim();
          if (name != null && name.isNotEmpty) {
            tags.add(name);
          }
        }
      }
    }

    return DriverRatingItemModel(
      id: _asInt(json['id']) ?? 0,
      rating: _asDouble(json['rating']) ?? 0,
      reviewerName: (json['reviewer_name'] as String?) ?? '',
      comment: json['comment'] as String?,
      reviewerAvatarUrl: json['reviewer_avatar_url'] as String?,
      createdAt: json['created_at'] as String?,
      tags: tags,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
