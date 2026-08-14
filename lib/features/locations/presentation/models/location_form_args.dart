class LocationFormArgs {
  const LocationFormArgs({
    this.isEdit = false,
    this.isOrderStop = false,
    this.id,
    this.name,
    this.formattedAddress,
    this.floorBuilding,
    this.phone,
    this.contactName,
    this.latitude,
    this.longitude,
    this.governorateId,
    this.isDefault = false,
    this.saveAddress = false,
    this.initialSearchQuery,
  });

  final bool isEdit;
  /// Home points-card flow: show contact/phone/floor/save fields.
  final bool isOrderStop;
  final int? id;
  final String? name;
  final String? formattedAddress;
  final String? floorBuilding;
  final String? phone;
  final String? contactName;
  final double? latitude;
  final double? longitude;
  final int? governorateId;
  final bool isDefault;
  final bool saveAddress;
  final String? initialSearchQuery;
}
