/// Shared shape for declared-value and weight range-picker bands.
/// Backend currently returns only `id` + `name` (no numeric representative).
class LookupBandModel {
  const LookupBandModel({required this.id, required this.name});

  final int id;
  final String name;

  factory LookupBandModel.fromJson(Map<String, dynamic> json) {
    return LookupBandModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] as String?) ?? '',
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
