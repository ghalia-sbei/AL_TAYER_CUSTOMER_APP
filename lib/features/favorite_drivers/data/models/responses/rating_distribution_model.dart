class RatingDistributionModel {
  const RatingDistributionModel({
    required this.stars,
    required this.count,
    required this.percentage,
  });

  final int stars;
  final int count;
  final int percentage;

  factory RatingDistributionModel.fromJson(Map<String, dynamic> json) {
    return RatingDistributionModel(
      stars: _asInt(json['stars']) ?? 0,
      count: _asInt(json['count']) ?? 0,
      percentage: _asRoundedInt(json['percentage']) ?? 0,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static int? _asRoundedInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed?.round();
    }
    return null;
  }
}
