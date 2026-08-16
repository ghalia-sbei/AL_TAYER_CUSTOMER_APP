import 'package:al_tayer_customer_app/features/place_order/data/models/stop_model.dart';

class SelectedLocationResult {
  const SelectedLocationResult({
    required this.latitude,
    required this.longitude,
    required this.formattedAddress,
    this.savedAddressId,
    this.governorateId,
    this.label,
    this.contactName,
    this.contactPhone,
    this.additionalDetails,
  });

  final double latitude;
  final double longitude;
  final String formattedAddress;
  final int? savedAddressId;
  final int? governorateId;
  final String? label;
  final String? contactName;
  final String? contactPhone;
  final String? additionalDetails;

  String get displayTitle {
    final trimmed = label?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return formattedAddress;
  }

  OrderStopModel toStop(String stopType) {
    return OrderStopModel(
      stopType: stopType,
      savedAddressId: savedAddressId,
      latitude: latitude,
      longitude: longitude,
      formattedAddress: formattedAddress,
      contactName: contactName,
      contactPhone: contactPhone,
      additionalDetails: additionalDetails,
    );
  }

  factory SelectedLocationResult.fromStop(OrderStopModel stop) {
    return SelectedLocationResult(
      latitude: stop.latitude ?? 0,
      longitude: stop.longitude ?? 0,
      formattedAddress: stop.formattedAddress ?? '',
      savedAddressId: stop.savedAddressId,
      label: stop.formattedAddress,
      contactName: stop.contactName,
      contactPhone: stop.contactPhone,
      additionalDetails: stop.additionalDetails,
    );
  }
}

/// Result when leaving the add-location map during the order-stop flow.
class LocationMapExit {
  const LocationMapExit({this.confirmed, this.previewAddress});

  final SelectedLocationResult? confirmed;
  final String? previewAddress;
}
