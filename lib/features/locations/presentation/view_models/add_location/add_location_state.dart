import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_suggestion_model.dart';

enum AddLocationStatus { initial, loading, success, failure }

enum AddLocationPhase {
  idle,
  searching,
  resolvingPlace,
  reverseGeocoding,
  submitting,
}

class AddLocationState {
  const AddLocationState({
    this.status = AddLocationStatus.initial,
    this.phase = AddLocationPhase.idle,
    this.isEdit = false,
    this.addressId,
    this.locationLabel = 'دمشق',
    this.formattedAddress,
    this.latitude,
    this.longitude,
    this.governorateId = 1,
    this.isDefault = false,
    this.initialIsDefault = false,
    this.suggestions = const [],
    this.showSuggestions = false,
    this.errorMessage,
    this.successMessage,
  });

  final AddLocationStatus status;
  final AddLocationPhase phase;
  final bool isEdit;
  final int? addressId;
  final String locationLabel;
  final String? formattedAddress;
  final double? latitude;
  final double? longitude;
  final int governorateId;
  final bool isDefault;
  /// Default flag when the form was opened (edit mode).
  final bool initialIsDefault;
  final List<PlaceSuggestionModel> suggestions;
  final bool showSuggestions;
  final String? errorMessage;
  final String? successMessage;

  bool get isSubmitting => phase == AddLocationPhase.submitting;
  bool get isResolvingLocation =>
      phase == AddLocationPhase.resolvingPlace ||
      phase == AddLocationPhase.reverseGeocoding;
  bool get canSubmit =>
      formattedAddress != null &&
      formattedAddress!.trim().isNotEmpty &&
      latitude != null &&
      longitude != null;
  bool get shouldSetAsDefault => isDefault && !initialIsDefault;
  bool get shouldUnsetAsDefault => !isDefault && initialIsDefault;

  AddLocationState copyWith({
    AddLocationStatus? status,
    AddLocationPhase? phase,
    bool? isEdit,
    int? addressId,
    String? locationLabel,
    String? formattedAddress,
    double? latitude,
    double? longitude,
    int? governorateId,
    bool? isDefault,
    bool? initialIsDefault,
    List<PlaceSuggestionModel>? suggestions,
    bool? showSuggestions,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearSuggestions = false,
  }) {
    return AddLocationState(
      status: status ?? this.status,
      phase: phase ?? this.phase,
      isEdit: isEdit ?? this.isEdit,
      addressId: addressId ?? this.addressId,
      locationLabel: locationLabel ?? this.locationLabel,
      formattedAddress: formattedAddress ?? this.formattedAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      governorateId: governorateId ?? this.governorateId,
      isDefault: isDefault ?? this.isDefault,
      initialIsDefault: initialIsDefault ?? this.initialIsDefault,
      suggestions:
          clearSuggestions ? const [] : suggestions ?? this.suggestions,
      showSuggestions: showSuggestions ?? this.showSuggestions,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }
}
