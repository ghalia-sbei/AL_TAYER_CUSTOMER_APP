class PricingEstimateItemModel {
  const PricingEstimateItemModel({
    required this.type,
    required this.amount,
    this.serviceId,
    this.name,
    this.quantity,
    this.unitPrice,
  });

  final String type;
  final double amount;
  final int? serviceId;
  final String? name;
  final int? quantity;
  final double? unitPrice;

  String get label => switch (type) {
        'base_fare' => 'أجرة الأساس',
        'distance_fare' => 'أجرة المسافة',
        'fuel_fare' => 'أجرة الوقود',
        'mid_stop_fee' => 'رسوم نقاط التوقف',
        'priority_fee' => 'رسوم الأولوية',
        'multiplier_adjustment' => 'تعديل المضاعف',
        'service' => name ?? 'خدمة إضافية',
        _ => type,
      };

  String get amountLabel => '${_format(amount)} ل.س';

  factory PricingEstimateItemModel.fromJson(Map<String, dynamic> json) {
    return PricingEstimateItemModel(
      type: (json['type'] as String?) ?? '',
      amount: _asDouble(json['amount']) ?? 0,
      serviceId: _asInt(json['service_id']),
      name: json['name'] as String?,
      quantity: _asInt(json['quantity']),
      unitPrice: _asDouble(json['unit_price']),
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _asDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static String _format(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}

/// One delivery-type pricing block (`regular` or `priority`) from estimate.
class PricingEstimateOptionModel {
  const PricingEstimateOptionModel({
    required this.items,
    required this.subtotal,
  });

  final List<PricingEstimateItemModel> items;
  final double subtotal;

  String get subtotalLabel => '${_format(subtotal)} ل.س';

  factory PricingEstimateOptionModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <PricingEstimateItemModel>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map<String, dynamic>) {
          items.add(PricingEstimateItemModel.fromJson(item));
        } else if (item is Map) {
          items.add(
            PricingEstimateItemModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return PricingEstimateOptionModel(
      items: items,
      subtotal: _asDouble(json['subtotal']) ?? 0,
    );
  }

  static double? _asDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static String _format(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}

/// Dual estimate response: shared route metadata + regular/priority prices.
class PricingEstimateModel {
  const PricingEstimateModel({
    required this.pricingRuleId,
    required this.currency,
    required this.distanceKm,
    required this.distanceMeters,
    required this.durationMinutes,
    required this.regular,
    required this.priority,
    this.fuelPriceUsed,
    this.multipliers,
  });

  final int pricingRuleId;
  final String currency;
  final double distanceKm;
  final int distanceMeters;
  final int durationMinutes;
  final double? fuelPriceUsed;
  final Map<String, dynamic>? multipliers;
  final PricingEstimateOptionModel regular;
  final PricingEstimateOptionModel priority;

  PricingEstimateOptionModel option({required bool isPriority}) =>
      isPriority ? priority : regular;

  factory PricingEstimateModel.fromJson(Map<String, dynamic> json) {
    final regularRaw = json['regular'];
    final priorityRaw = json['priority'];

    // Backward-compatible: old single-option payload with top-level items/subtotal.
    if (regularRaw is! Map && priorityRaw is! Map && json.containsKey('items')) {
      final single = PricingEstimateOptionModel.fromJson(json);
      return PricingEstimateModel(
        pricingRuleId: _asInt(json['pricing_rule_id']) ?? 0,
        currency: (json['currency'] as String?) ?? 'SYP',
        distanceKm: _asDouble(json['distance_km']) ?? 0,
        distanceMeters: _asInt(json['distance_meters']) ?? 0,
        durationMinutes: _asInt(json['duration_minutes']) ?? 0,
        fuelPriceUsed: _asDouble(json['fuel_price_used']),
        multipliers: _asMap(json['multipliers']),
        regular: single,
        priority: single,
      );
    }

    return PricingEstimateModel(
      pricingRuleId: _asInt(json['pricing_rule_id']) ?? 0,
      currency: (json['currency'] as String?) ?? 'SYP',
      distanceKm: _asDouble(json['distance_km']) ?? 0,
      distanceMeters: _asInt(json['distance_meters']) ?? 0,
      durationMinutes: _asInt(json['duration_minutes']) ?? 0,
      fuelPriceUsed: _asDouble(json['fuel_price_used']),
      multipliers: _asMap(json['multipliers']),
      regular: regularRaw is Map
          ? PricingEstimateOptionModel.fromJson(
              Map<String, dynamic>.from(regularRaw),
            )
          : const PricingEstimateOptionModel(items: [], subtotal: 0),
      priority: priorityRaw is Map
          ? PricingEstimateOptionModel.fromJson(
              Map<String, dynamic>.from(priorityRaw),
            )
          : const PricingEstimateOptionModel(items: [], subtotal: 0),
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? _asDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}
