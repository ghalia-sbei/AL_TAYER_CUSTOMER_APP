class LocationFormArgs {
  const LocationFormArgs({
    this.isEdit = false,
    this.isOrderStop = false,
    this.lockSearch = false,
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
    this.placeId,
  });

  final bool isEdit;
  /// Home points-card flow: show contact/phone/floor/save fields.
  final bool isOrderStop;
  /// When true, search bar is read-only (chosen place / current location).
  final bool lockSearch;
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
  /// When set, resolve this place on open (order-stop suggestion pick).
  final String? placeId;
}
