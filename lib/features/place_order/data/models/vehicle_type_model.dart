class VehicleTypeModel {
  const VehicleTypeModel({
    required this.id,
    required this.name,
    this.icon,
    this.description,
    this.maxWeightKg,
    this.maxLengthCm,
    this.maxWidthCm,
    this.maxHeightCm,
  });

  final int id;
  final String name;
  final String? icon;
  final String? description;
  final num? maxWeightKg;
  final num? maxLengthCm;
  final num? maxWidthCm;
  final num? maxHeightCm;

  String get dimensionsLabel {
    final l = maxLengthCm ?? 0;
    final w = maxWidthCm ?? 0;
    final h = maxHeightCm ?? 0;
    if (l == 0 && w == 0 && h == 0) return '';
    final lm = (l / 100).toStringAsFixed(1);
    final wm = (w / 100).toStringAsFixed(1);
    final hm = (h / 100).toStringAsFixed(1);
    return '$lm*$wm*$hm متر';
  }

  String get weightLabel {
    if (maxWeightKg == null || maxWeightKg == 0) return '';
    final w = maxWeightKg!;
    final formatted =
        w == w.roundToDouble() ? w.toInt().toString() : w.toString();
    return 'حد أقصى $formatted كغ';
  }

  factory VehicleTypeModel.fromJson(Map<String, dynamic> json) {
    return VehicleTypeModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] as String?) ?? '',
      icon: json['icon'] as String?,
      description: json['description'] as String?,
      maxWeightKg: _asNum(json['max_weight_kg']),
      maxLengthCm: _asNum(json['max_length_cm']),
      maxWidthCm: _asNum(json['max_width_cm']),
      maxHeightCm: _asNum(json['max_height_cm']),
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static num? _asNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }
}
