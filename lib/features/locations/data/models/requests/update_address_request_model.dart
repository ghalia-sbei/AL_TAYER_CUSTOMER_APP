class UpdateAddressRequestModel {
  const UpdateAddressRequestModel({
    this.label,
    this.formattedAddress,
    this.latitude,
    this.longitude,
    this.governorateId,
    this.isDefault,
  });

  final String? label;
  final String? formattedAddress;
  final double? latitude;
  final double? longitude;
  final int? governorateId;
  final bool? isDefault;

  Map<String, dynamic> toJson() {
    return {
      if (label != null) 'label': label,
      if (formattedAddress != null) 'formatted_address': formattedAddress,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (governorateId != null) 'governorate_id': governorateId,
      if (isDefault != null) 'is_default': isDefault,
    };
  }
}
