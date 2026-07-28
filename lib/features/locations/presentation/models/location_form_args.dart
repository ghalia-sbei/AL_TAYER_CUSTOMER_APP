class LocationFormArgs {
  const LocationFormArgs({
    this.isEdit = false,
    this.searchAddress,
    this.name,
    this.floor,
    this.phone,
    this.contactName,
    this.isDefault = false,
  });

  final bool isEdit;
  final String? searchAddress;
  final String? name;
  final String? floor;
  final String? phone;
  final String? contactName;
  final bool isDefault;
}
