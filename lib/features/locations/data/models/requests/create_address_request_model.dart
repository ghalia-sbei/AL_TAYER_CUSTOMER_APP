class CreateAddressRequestModel {
  const CreateAddressRequestModel({
    required this.governorateId,
    required this.formattedAddress,
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  final int governorateId;
  final String formattedAddress;
  final double latitude;
  final double longitude;
  final String label;

  Map<String, dynamic> toJson() => {
        'governorate_id': governorateId,
        'formatted_address': formattedAddress,
        'latitude': latitude,
        'longitude': longitude,
        'label': label,
      };
}
