class VehicleServiceModel {
  const VehicleServiceModel({
    required this.id,
    required this.name,
    required this.priceType,
    required this.amount,
    this.description,
    this.icon,
    this.priceTypeLabel,
    this.minQuantity,
    this.maxQuantity,
  });

  final int id;
  final String name;
  final String? description;
  final String? icon;
  final String priceType;
  final String? priceTypeLabel;
  final double amount;
  final int? minQuantity;
  final int? maxQuantity;

  bool get isFixed => priceType == 'fixed';
  bool get isPerUnit => priceType == 'per_unit';
  bool get isFree => amount == 0;

  String get amountLabel => isFree ? 'مجاناً' : '${_formatAmount(amount)} ل.س';

  factory VehicleServiceModel.fromJson(Map<String, dynamic> json) {
    return VehicleServiceModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      icon: json['icon'] as String?,
      priceType: (json['price_type'] as String?) ?? 'fixed',
      priceTypeLabel: json['price_type_label'] as String?,
      amount: _asDouble(json['amount']) ?? 0,
      minQuantity: _asInt(json['min_quantity']),
      maxQuantity: _asInt(json['max_quantity']),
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

  static String _formatAmount(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}
