class OrderFinancialModel {
  const OrderFinancialModel({
    required this.subtotal,
    required this.discountTotal,
    required this.finalPrice,
    required this.currency,
    this.taxTotal = 0,
    this.items = const [],
  });

  final double subtotal;
  final double discountTotal;
  final double taxTotal;
  final double finalPrice;
  final String currency;
  final List<Map<String, dynamic>> items;

  String get currencyLabel => currency == 'SYP' ? 'ل.س' : currency;
  String get finalPriceLabel => '${_format(finalPrice)} $currencyLabel';
  String get subtotalLabel => '${_format(subtotal)} $currencyLabel';
  String get discountLabel =>
      discountTotal > 0 ? '-${_format(discountTotal)} $currencyLabel' : '';
  String get taxLabel =>
      taxTotal > 0 ? '${_format(taxTotal)} $currencyLabel' : '';

  factory OrderFinancialModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <Map<String, dynamic>>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map<String, dynamic>) {
          items.add(item);
        } else if (item is Map) {
          items.add(Map<String, dynamic>.from(item));
        }
      }
    }
    return OrderFinancialModel(
      subtotal: _asDouble(json['subtotal']) ?? 0,
      discountTotal: _asDouble(json['discount_total']) ?? 0,
      taxTotal: _asDouble(json['tax_total']) ?? 0,
      finalPrice: _asDouble(json['final_price']) ?? 0,
      currency: (json['currency'] as String?) ?? 'SYP',
      items: items,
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

class OrderPaymentModel {
  const OrderPaymentModel({
    required this.method,
    required this.status,
    required this.amount,
    this.cashCollectionStopId,
  });

  final String method;
  final String status;
  final double amount;
  final int? cashCollectionStopId;

  String get methodLabel => switch (method) {
        'wallet' => 'المحفظة',
        'cash' => 'الدفع النقدي',
        'mtn' => 'كاش MTN',
        'credit_card' => 'الدفع الالكتروني',
        _ => method,
      };

  factory OrderPaymentModel.fromJson(Map<String, dynamic> json) {
    return OrderPaymentModel(
      method: (json['method'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      amount: _asDouble(json['amount']) ?? 0,
      cashCollectionStopId: _asInt(json['cash_collection_stop_id']),
    );
  }

  static double? _asDouble(dynamic v) {
    if (v is double) return v;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}

class OrderStopResponseModel {
  const OrderStopResponseModel({
    required this.id,
    required this.stopType,
    this.formattedAddress,
    this.contactName,
    this.contactPhone,
    this.additionalDetails,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String stopType;
  final String? formattedAddress;
  final String? contactName;
  final String? contactPhone;
  final String? additionalDetails;
  final double? latitude;
  final double? longitude;

  bool get isPickup => stopType == 'pickup';
  bool get isDropoff => stopType == 'dropoff';

  factory OrderStopResponseModel.fromJson(Map<String, dynamic> json) {
    return OrderStopResponseModel(
      id: _asInt(json['id']) ?? 0,
      stopType: (json['stop_type'] as String?) ?? '',
      formattedAddress: (json['formatted_address'] as String?) ??
          (json['address'] as String?) ??
          (json['label'] as String?),
      contactName: json['contact_name'] as String?,
      contactPhone: json['contact_phone'] as String?,
      additionalDetails: json['additional_details'] as String?,
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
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
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.statusLabel,
    this.vehicleType,
    this.governorate,
    this.deliveryType,
    this.scheduledAt,
    this.estimatedDistanceMeters,
    this.estimatedDurationMinutes,
    this.stops = const [],
    this.services = const [],
    this.cargoCategories = const [],
    this.handlingInstructions = const [],
    this.shipment,
    this.financial,
    this.payment,
    this.coupon,
    this.createdAt,
    this.cancelReason,
    this.cancelDescription,
    this.driverId,
    this.driverName,
    this.driverAvatarUrl,
    this.driverPhone,
    this.driverVehicleLabel,
    this.driverRating,
  });

  final int id;
  final String orderNumber;
  final String status;
  final String statusLabel;
  final Map<String, dynamic>? vehicleType;
  final Map<String, dynamic>? governorate;
  final String? deliveryType;
  final String? scheduledAt;
  final int? estimatedDistanceMeters;
  final int? estimatedDurationMinutes;
  final List<OrderStopResponseModel> stops;
  final List<Map<String, dynamic>> services;
  final List<Map<String, dynamic>> cargoCategories;
  final List<Map<String, dynamic>> handlingInstructions;
  final Map<String, dynamic>? shipment;
  final OrderFinancialModel? financial;
  final OrderPaymentModel? payment;
  final Map<String, dynamic>? coupon;
  final String? createdAt;
  final String? cancelReason;
  final String? cancelDescription;
  final int? driverId;
  final String? driverName;
  final String? driverAvatarUrl;
  final String? driverPhone;
  final String? driverVehicleLabel;
  final double? driverRating;

  bool get isPriority => deliveryType == 'priority';
  bool get isScheduled => scheduledAt != null && scheduledAt!.isNotEmpty;

  String get vehicleName =>
      (vehicleType?['name'] as String?) ?? '';

  String get pickupAddress {
    final pickup = stops.where((s) => s.isPickup).firstOrNull;
    final address = pickup?.formattedAddress?.trim() ?? '';
    if (address.isNotEmpty) return address;
    if (stops.isEmpty) return '';
    return stops.first.formattedAddress?.trim() ?? '';
  }

  String get dropoffAddress {
    final dropoff = stops.where((s) => s.isDropoff).firstOrNull;
    final address = dropoff?.formattedAddress?.trim() ?? '';
    if (address.isNotEmpty) return address;
    if (stops.length < 2) return '';
    return stops.last.formattedAddress?.trim() ?? '';
  }

  int get midStopsCount =>
      stops.where((s) => !s.isPickup && !s.isDropoff).length;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawStops = json['stops'];
    final stops = <OrderStopResponseModel>[];
    if (rawStops is List) {
      for (final s in rawStops) {
        if (s is Map<String, dynamic>) {
          stops.add(OrderStopResponseModel.fromJson(s));
        }
      }
    }

    final driverRaw = json['driver'];
    Map<String, dynamic>? driverMap;
    if (driverRaw is Map<String, dynamic>) {
      driverMap = driverRaw;
    } else if (driverRaw is Map) {
      driverMap = Map<String, dynamic>.from(driverRaw);
    }

    final driverFirst = (driverMap?['first_name'] as String?)?.trim() ?? '';
    final driverLast = (driverMap?['last_name'] as String?)?.trim() ?? '';
    final driverComposed = [driverFirst, driverLast]
        .where((p) => p.isNotEmpty)
        .join(' ');
    final driverFullNameField =
        (driverMap?['full_name'] as String?)?.trim() ?? '';
    final driverNameField = (driverMap?['name'] as String?)?.trim() ?? '';
    final resolvedDriverName = driverFullNameField.isNotEmpty
        ? driverFullNameField
        : (driverComposed.isNotEmpty
            ? driverComposed
            : (driverNameField.isNotEmpty ? driverNameField : null));

    final driverVehicleRaw = driverMap?['vehicle_type'];
    String? driverVehicleLabel;
    if (driverVehicleRaw is String && driverVehicleRaw.trim().isNotEmpty) {
      driverVehicleLabel = driverVehicleRaw.trim();
    } else if (driverVehicleRaw is Map) {
      final name = (driverVehicleRaw['name'] as String?)?.trim();
      if (name != null && name.isNotEmpty) driverVehicleLabel = name;
    }

    return OrderModel(
      id: _asInt(json['id']) ?? 0,
      orderNumber: (json['order_number'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      statusLabel: (json['status_label'] as String?) ?? '',
      vehicleType: json['vehicle_type'] as Map<String, dynamic>?,
      governorate: json['governorate'] as Map<String, dynamic>?,
      deliveryType: json['delivery_type'] as String?,
      scheduledAt: json['scheduled_at'] as String?,
      estimatedDistanceMeters: _asInt(json['estimated_distance_meters']),
      estimatedDurationMinutes: _asInt(json['estimated_duration_minutes']),
      stops: stops,
      services: _asMaps(json['services']),
      cargoCategories: _asMaps(json['cargo_categories']),
      handlingInstructions: _asMaps(json['handling_instructions']),
      shipment: json['shipment'] as Map<String, dynamic>?,
      financial: json['financial'] is Map<String, dynamic>
          ? OrderFinancialModel.fromJson(
              json['financial'] as Map<String, dynamic>)
          : null,
      payment: json['payment'] is Map<String, dynamic>
          ? OrderPaymentModel.fromJson(
              json['payment'] as Map<String, dynamic>)
          : null,
      coupon: json['coupon'] as Map<String, dynamic>?,
      createdAt: json['created_at'] as String?,
      cancelReason: json['cancel_reason'] as String?,
      cancelDescription: json['cancel_description'] as String?,
      driverId: _asInt(driverMap?['id']) ?? _asInt(json['driver_id']),
      driverName: resolvedDriverName,
      driverAvatarUrl: (driverMap?['avatar_url'] as String?) ??
          (driverMap?['avatar'] as String?),
      driverPhone: (driverMap?['driver_number'] as String?)?.trim() ??
          (driverMap?['phone'] as String?)?.trim(),
      driverVehicleLabel: driverVehicleLabel,
      driverRating: _asDouble(driverMap?['average_rating']),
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

  static List<Map<String, dynamic>> _asMaps(dynamic raw) {
    if (raw is! List) return const [];
    final list = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        list.add(item);
      } else if (item is Map) {
        list.add(Map<String, dynamic>.from(item));
      }
    }
    return list;
  }
}
