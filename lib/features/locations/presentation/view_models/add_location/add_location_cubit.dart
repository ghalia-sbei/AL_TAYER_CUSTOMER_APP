import 'package:al_tayer_customer_app/features/locations/data/models/requests/create_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/requests/update_address_request_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/saved_address_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/repositories/locations_repository.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/selected_location_result.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/add_location/add_location_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddLocationCubit extends Cubit<AddLocationState> {
  AddLocationCubit(
    this._repository, {
    LocationFormArgs args = const LocationFormArgs(),
  }) : super(
         AddLocationState(
           isEdit: args.isEdit,
           addressId: args.id,
           locationLabel: args.formattedAddress?.isNotEmpty == true
               ? args.formattedAddress!
               : 'دمشق',
           formattedAddress: args.formattedAddress,
           latitude: args.latitude,
           longitude: args.longitude,
           governorateId: args.governorateId ?? 1,
           isDefault: args.isDefault,
           initialIsDefault: args.isDefault,
         ),
       );

  final LocationsRepository _repository;
  int _searchRequestId = 0;

  /// Temporary default until governorate is returned by places APIs.
  static const int defaultGovernorateId = 1;

  static String _localPhoneDigits(String phone) {
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('963')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return digits;
  }

  void setDefault(bool value) {
    emit(state.copyWith(isDefault: value));
  }

  void hideSuggestions() {
    emit(state.copyWith(showSuggestions: false));
  }

  /// Search only when the user presses done on the keyboard.
  void submitSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          showSuggestions: false,
          clearSuggestions: true,
        ),
      );
      return;
    }
    _searchPlaces(trimmed);
  }

  Future<void> _searchPlaces(String query) async {
    emit(
      state.copyWith(
        phase: AddLocationPhase.searching,
        locationLabel: 'جاري البحث عن الموقع...',
        showSuggestions: true,
        clearError: true,
      ),
    );

    final requestId = ++_searchRequestId;
    final result = await _repository.searchPlaces(query);
    if (requestId != _searchRequestId || isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          status: AddLocationStatus.failure,
          errorMessage: failure.message,
          showSuggestions: false,
          clearSuggestions: true,
          locationLabel: state.formattedAddress ?? 'دمشق',
        ),
      ),
      (suggestions) => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          suggestions: suggestions,
          showSuggestions: suggestions.isNotEmpty,
          locationLabel: state.formattedAddress ?? 'دمشق',
          clearError: true,
        ),
      ),
    );
  }

  Future<void> selectSuggestion({
    required String placeId,
    required String description,
  }) async {
    emit(
      state.copyWith(
        phase: AddLocationPhase.resolvingPlace,
        locationLabel: 'جاري البحث عن الموقع...',
        showSuggestions: false,
        clearSuggestions: true,
        clearError: true,
      ),
    );

    final result = await _repository.getPlaceDetails(placeId);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          status: AddLocationStatus.failure,
          errorMessage: failure.message,
          locationLabel: state.formattedAddress ?? description,
        ),
      ),
      (place) => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          status: AddLocationStatus.initial,
          locationLabel: place.formattedAddress,
          formattedAddress: place.formattedAddress,
          latitude: place.latitude,
          longitude: place.longitude,
          governorateId: place.governorateId ?? state.governorateId,
          clearError: true,
        ),
      ),
    );
  }

  /// Call this when the map pin settles on a new position.
  Future<void> onPinMoved({
    required double latitude,
    required double longitude,
  }) async {
    const epsilon = 0.00008;
    final sameSpot =
        state.latitude != null &&
        state.longitude != null &&
        (state.latitude! - latitude).abs() < epsilon &&
        (state.longitude! - longitude).abs() < epsilon &&
        state.formattedAddress != null;

    if (sameSpot || state.phase == AddLocationPhase.reverseGeocoding) {
      return;
    }

    emit(
      state.copyWith(
        phase: AddLocationPhase.reverseGeocoding,
        locationLabel: 'جاري البحث عن الموقع...',
        latitude: latitude,
        longitude: longitude,
        clearError: true,
      ),
    );

    final result = await _repository.reverseGeocode(
      latitude: latitude,
      longitude: longitude,
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          status: AddLocationStatus.failure,
          errorMessage: failure.message,
          locationLabel: state.formattedAddress ?? 'دمشق',
        ),
      ),
      (place) => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          locationLabel: place.formattedAddress,
          formattedAddress: place.formattedAddress,
          latitude: place.latitude != 0 ? place.latitude : latitude,
          longitude: place.longitude != 0 ? place.longitude : longitude,
          governorateId: place.governorateId ?? state.governorateId,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> submit({required String label}) async {
    final trimmedLabel = label.trim();
    if (trimmedLabel.isEmpty) {
      emit(
        state.copyWith(
          status: AddLocationStatus.failure,
          errorMessage: 'يرجى إدخال اسم العنوان',
        ),
      );
      return;
    }

    if (!state.canSubmit) {
      emit(
        state.copyWith(
          status: AddLocationStatus.failure,
          errorMessage: 'يرجى اختيار موقع من البحث أولاً',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        phase: AddLocationPhase.submitting,
        status: AddLocationStatus.loading,
        clearError: true,
        clearSuccess: true,
      ),
    );

    if (state.isEdit && state.addressId != null) {
      await _submitEdit(trimmedLabel);
    } else {
      await _submitCreate(trimmedLabel);
    }
  }

  Future<void> _submitCreate(String label) async {
    final result = await _repository.createAddress(
      CreateAddressRequestModel(
        governorateId: state.governorateId,
        formattedAddress: state.formattedAddress!,
        latitude: state.latitude!,
        longitude: state.longitude!,
        label: label,
      ),
    );

    await result.fold(
      (failure) async => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          status: AddLocationStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (created) async {
        final synced = await _syncIsDefault(
          created.id,
          currentlyDefault: created.isDefault,
        );
        if (!synced) return;

        emit(
          state.copyWith(
            phase: AddLocationPhase.idle,
            status: AddLocationStatus.success,
            successMessage: 'تم حفظ العنوان بنجاح.',
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> _submitEdit(String label) async {
    final updateResult = await _repository.updateAddress(
      state.addressId!,
      UpdateAddressRequestModel(
        label: label,
        formattedAddress: state.formattedAddress,
        latitude: state.latitude,
        longitude: state.longitude,
        governorateId: state.governorateId,
      ),
    );

    await updateResult.fold(
      (failure) async => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          status: AddLocationStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) async {
        final synced = await _syncIsDefault(
          state.addressId!,
          currentlyDefault: state.initialIsDefault,
        );
        if (!synced) return;

        emit(
          state.copyWith(
            phase: AddLocationPhase.idle,
            status: AddLocationStatus.success,
            successMessage: 'تم تعديل العنوان بنجاح.',
            clearError: true,
          ),
        );
      },
    );
  }

  /// Confirms a stop for the home points-card flow.
  /// Saves the address only when [saveAddress] is true.
  Future<SelectedLocationResult?> submitOrderStop({
    required String label,
    required String contactName,
    required String contactPhone,
    required String additionalDetails,
    required bool saveAddress,
    int? existingSavedAddressId,
  }) async {
    final trimmedContactName = contactName.trim();
    final trimmedPhone = contactPhone.trim();
    final trimmedLabel = label.trim();

    if (trimmedContactName.isEmpty) {
      emit(
        state.copyWith(
          status: AddLocationStatus.failure,
          errorMessage: 'يرجى إدخال اسم التواصل',
        ),
      );
      return null;
    }

    if (_localPhoneDigits(trimmedPhone).length != 9) {
      emit(
        state.copyWith(
          status: AddLocationStatus.failure,
          errorMessage: 'يجب أن يتكون رقم الهاتف من 9 أرقام',
        ),
      );
      return null;
    }

    if (!state.canSubmit) {
      emit(
        state.copyWith(
          status: AddLocationStatus.failure,
          errorMessage: 'يرجى اختيار موقع من البحث أولاً',
        ),
      );
      return null;
    }

    if (saveAddress && trimmedLabel.isEmpty) {
      emit(
        state.copyWith(
          status: AddLocationStatus.failure,
          errorMessage: 'يرجى إدخال اسم العنوان',
        ),
      );
      return null;
    }

    var savedAddressId = existingSavedAddressId;

    if (saveAddress && savedAddressId == null) {
      emit(
        state.copyWith(
          phase: AddLocationPhase.submitting,
          status: AddLocationStatus.loading,
          clearError: true,
          clearSuccess: true,
        ),
      );

      final created = await _createAddress(trimmedLabel);
      if (created == null) return null;
      savedAddressId = created.id;
    } else if (savedAddressId != null &&
        (state.shouldSetAsDefault || state.shouldUnsetAsDefault)) {
      emit(
        state.copyWith(
          phase: AddLocationPhase.submitting,
          status: AddLocationStatus.loading,
          clearError: true,
          clearSuccess: true,
        ),
      );
      final synced = await _syncIsDefault(
        savedAddressId,
        currentlyDefault: state.initialIsDefault,
      );
      if (!synced) return null;
    }

    emit(
      state.copyWith(
        phase: AddLocationPhase.idle,
        status: AddLocationStatus.initial,
        clearError: true,
      ),
    );

    return SelectedLocationResult(
      latitude: state.latitude!,
      longitude: state.longitude!,
      formattedAddress: state.formattedAddress!,
      savedAddressId: savedAddressId,
      governorateId: state.governorateId,
      label: trimmedLabel.isEmpty ? null : trimmedLabel,
      contactName: trimmedContactName,
      contactPhone: trimmedPhone,
      additionalDetails: additionalDetails.trim().isEmpty
          ? null
          : additionalDetails.trim(),
    );
  }

  Future<SavedAddressModel?> _createAddress(String label) async {
    final result = await _repository.createAddress(
      CreateAddressRequestModel(
        governorateId: state.governorateId,
        formattedAddress: state.formattedAddress!,
        latitude: state.latitude!,
        longitude: state.longitude!,
        label: label,
      ),
    );

    SavedAddressModel? created;
    result.fold(
      (failure) => emit(
        state.copyWith(
          phase: AddLocationPhase.idle,
          status: AddLocationStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (value) => created = value,
    );
    final address = created;
    if (address == null) return null;

    final synced = await _syncIsDefault(
      address.id,
      currentlyDefault: address.isDefault,
    );
    if (!synced) return null;

    return address;
  }

  Future<bool> _syncIsDefault(
    int addressId, {
    required bool currentlyDefault,
  }) async {
    if (state.isDefault && !currentlyDefault) {
      final result = await _repository.setDefaultAddress(addressId);
      return result.fold((failure) {
        emit(
          state.copyWith(
            phase: AddLocationPhase.idle,
            status: AddLocationStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return false;
      }, (_) => true);
    }

    if (!state.isDefault && currentlyDefault) {
      final result = await _repository.updateAddress(
        addressId,
        const UpdateAddressRequestModel(isDefault: false),
      );
      return result.fold((failure) {
        emit(
          state.copyWith(
            phase: AddLocationPhase.idle,
            status: AddLocationStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return false;
      }, (_) => true);
    }

    return true;
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
