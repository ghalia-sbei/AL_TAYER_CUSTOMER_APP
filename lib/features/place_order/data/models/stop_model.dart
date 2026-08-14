import 'dart:math' as math;

/// A stop in the order. Either references a saved address or has raw coordinates.
class OrderStopModel {
  const OrderStopModel({
    required this.stopType,
    this.savedAddressId,
    this.latitude,
    this.longitude,
    this.formattedAddress,
    this.contactName,
    this.contactPhone,
    this.additionalDetails,
  });

  final String stopType;
  final int? savedAddressId;
  final double? latitude;
  final double? longitude;
  final String? formattedAddress;
  final String? contactName;
  final String? contactPhone;
  final String? additionalDetails;

  bool get isPickup => stopType == 'pickup';
  bool get isDropoff => stopType == 'dropoff';
  bool get isIntermediate => stopType == 'intermediate';

  bool get usesSavedAddress => savedAddressId != null;

  String get displayAddress => formattedAddress ?? '';

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{'stop_type': stopType};
    if (savedAddressId != null) {
      map['saved_address_id'] = savedAddressId;
    } else {
      map['latitude'] = latitude;
      map['longitude'] = longitude;
      map['formatted_address'] = formattedAddress;
    }
    if (contactName != null) map['contact_name'] = contactName;
    if (contactPhone != null) map['contact_phone'] = contactPhone;
    if (additionalDetails != null && additionalDetails!.isNotEmpty) {
      map['additional_details'] = additionalDetails;
    }
    return map;
  }

  /// Payload for POST /v1/customer/pricing/estimate.
  Map<String, dynamic> toEstimateJson({required int sequenceNumber}) {
    final map = <String, dynamic>{
      'sequence_number': sequenceNumber,
      'stop_type': stopType,
    };
    if (savedAddressId != null) {
      map['saved_address_id'] = savedAddressId;
    }
    if (latitude != null) map['latitude'] = latitude;
    if (longitude != null) map['longitude'] = longitude;
    if (formattedAddress != null) {
      map['formatted_address'] = formattedAddress;
    }
    if (contactName != null) map['contact_name'] = contactName;
    if (contactPhone != null) map['contact_phone'] = contactPhone;
    map['additional_details'] = additionalDetails;
    return map;
  }

  static double distanceKmBetween(List<OrderStopModel> stops) {
    var total = 0.0;
    for (var i = 0; i < stops.length - 1; i++) {
      final from = stops[i];
      final to = stops[i + 1];
      if (from.latitude == null ||
          from.longitude == null ||
          to.latitude == null ||
          to.longitude == null) {
        continue;
      }
      total += _haversineKm(
        from.latitude!,
        from.longitude!,
        to.latitude!,
        to.longitude!,
      );
    }
    return double.parse(total.toStringAsFixed(2));
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;

  OrderStopModel copyWith({
    String? stopType,
    int? savedAddressId,
    double? latitude,
    double? longitude,
    String? formattedAddress,
    String? contactName,
    String? contactPhone,
    String? additionalDetails,
    bool clearSavedAddressId = false,
  }) {
    return OrderStopModel(
      stopType: stopType ?? this.stopType,
      savedAddressId:
          clearSavedAddressId ? null : (savedAddressId ?? this.savedAddressId),
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      formattedAddress: formattedAddress ?? this.formattedAddress,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      additionalDetails: additionalDetails ?? this.additionalDetails,
    );
  }
}
