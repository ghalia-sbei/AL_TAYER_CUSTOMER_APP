class RatingTagModel {
  const RatingTagModel({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory RatingTagModel.fromJson(Map<String, dynamic> json) {
    return RatingTagModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] as String?)?.trim() ?? '',
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
