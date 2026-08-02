import 'package:al_tayer_customer_app/features/locations/data/models/responses/saved_address_model.dart';

enum MyLocationsStatus { initial, loading, success, failure }

enum MyLocationsAction { none, delete, setDefault }

class MyLocationsState {
  const MyLocationsState({
    this.status = MyLocationsStatus.initial,
    this.addresses = const [],
    this.action = MyLocationsAction.none,
    this.actingAddressId,
    this.errorMessage,
    this.successMessage,
  });

  final MyLocationsStatus status;
  final List<SavedAddressModel> addresses;
  final MyLocationsAction action;
  final int? actingAddressId;
  final String? errorMessage;
  final String? successMessage;

  bool get isLoading => status == MyLocationsStatus.loading;
  bool get isEmpty => addresses.isEmpty;

  MyLocationsState copyWith({
    MyLocationsStatus? status,
    List<SavedAddressModel>? addresses,
    MyLocationsAction? action,
    int? actingAddressId,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearActingId = false,
  }) {
    return MyLocationsState(
      status: status ?? this.status,
      addresses: addresses ?? this.addresses,
      action: action ?? this.action,
      actingAddressId:
          clearActingId ? null : actingAddressId ?? this.actingAddressId,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }
}
