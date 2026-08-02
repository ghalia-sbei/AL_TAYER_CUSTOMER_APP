class PlaceDetailsModel {
  const PlaceDetailsModel({
    required this.id,
    required this.formattedAddress,
    required this.latitude,
    required this.longitude,
    this.governorateId,
  });

  final String id;
  final String formattedAddress;
  final double latitude;
  final double longitude;
  final int? governorateId;

  factory PlaceDetailsModel.fromJson(Map<String, dynamic> json) {
    final location = json['location'];
    double? lat;
    double? lng;
    if (location is Map<String, dynamic>) {
      lat = _asDouble(location['latitude'] ?? location['lat']);
      lng = _asDouble(location['longitude'] ?? location['lng']);
    }

    return PlaceDetailsModel(
      id: (json['id'] ?? json['placeId'] ?? '') as String,
      formattedAddress:
          (json['formattedAddress'] ?? json['formatted_address'] ?? '')
              as String,
      latitude: lat ?? _asDouble(json['latitude']) ?? 0,
      longitude: lng ?? _asDouble(json['longitude']) ?? 0,
      governorateId: _asInt(json['governorate_id'] ?? json['governorateId']),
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
