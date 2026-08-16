import 'dart:async';

import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/cargo_category_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/coupon_validation_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/handling_instruction_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/lookup_band_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/pricing_estimate_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/stop_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_service_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_type_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/repositories/place_order_repository.dart';
import 'package:al_tayer_customer_app/features/wallet/data/repositories/wallet_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlaceOrderState {
  const PlaceOrderState({
    this.vehicleTypes = const [],
    this.isLoadingVehicles = false,
    this.selectedVehicleIndex,
    this.vehicleServices = const [],
    this.selectedServiceQuantities = const {},
    this.cargoCategories = const [],
    this.handlingInstructions = const [],
    this.declaredValueBands = const [],
    this.weightBands = const [],
    this.stops = const [],
    this.isPriority = false,
    this.scheduledAt,
    this.estimate,
    this.isEstimating = false,
    this.coupon,
    this.couponCode,
    this.walletBalance = 0,
    this.walletCurrency = 'SYP',
    this.paymentMethod = 'cash',
    this.cashCollectionStopIndex,
    this.contactPhone = '',
    this.driverNotes = '',
    this.assignmentStrategy = 'standard',
    this.selectedCargoCategoryIds = const {},
    this.selectedHandlingInstructionIds = const {},
    this.packageCount = 1,
    this.selectedDeclaredValueBandId,
    this.selectedWeightBandId,
    this.declaredValue,
    this.weightKg,
    this.shipmentImagePaths = const [],
    this.isSubmitting = false,
    this.createdOrder,
    this.errorMessage,
    this.successMessage,
    this.governorateId = 1,
  });

  final List<VehicleTypeModel> vehicleTypes;
  final bool isLoadingVehicles;
  final int? selectedVehicleIndex;
  final List<VehicleServiceModel> vehicleServices;
  final Map<int, int> selectedServiceQuantities;
  final List<CargoCategoryModel> cargoCategories;
  final List<HandlingInstructionModel> handlingInstructions;
  final List<LookupBandModel> declaredValueBands;
  final List<LookupBandModel> weightBands;
  final List<OrderStopModel> stops;
  final bool isPriority;
  final DateTime? scheduledAt;
  final PricingEstimateModel? estimate;
  final bool isEstimating;
  final CouponValidationModel? coupon;
  final String? couponCode;
  final double walletBalance;
  final String walletCurrency;
  final String paymentMethod;
  final int? cashCollectionStopIndex;
  final String contactPhone;
  final String driverNotes;
  final String assignmentStrategy;
  final Set<int> selectedCargoCategoryIds;
  final Set<int> selectedHandlingInstructionIds;
  final int packageCount;
  final int? selectedDeclaredValueBandId;
  final int? selectedWeightBandId;
  final double? declaredValue;
  final double? weightKg;
  final List<String> shipmentImagePaths;
  final bool isSubmitting;
  final OrderModel? createdOrder;
  final String? errorMessage;
  final String? successMessage;
  final int governorateId;

  VehicleTypeModel? get selectedVehicle {
    if (selectedVehicleIndex == null ||
        selectedVehicleIndex! >= vehicleTypes.length) {
      return null;
    }
    return vehicleTypes[selectedVehicleIndex!];
  }

  PricingEstimateOptionModel? get normalEstimate => estimate?.regular;

  PricingEstimateOptionModel? get priorityEstimate => estimate?.priority;

  PricingEstimateOptionModel? get activeEstimate =>
      estimate?.option(isPriority: isPriority);

  double get orderTotal {
    final subtotal = activeEstimate?.subtotal ?? 0;
    final discount = coupon?.discountAmount ?? 0;
    return (subtotal - discount).clamp(0, double.infinity);
  }

  String get orderTotalLabel {
    final currency = estimate?.currency ?? 'SYP';
    final label = currency == 'SYP' ? 'ل.س' : currency;
    return '${_format(orderTotal)} $label';
  }

  bool get canEstimate =>
      selectedVehicle != null &&
      governorateId > 0 &&
      stops.length >= 2 &&
      stops.any((s) => s.isPickup) &&
      stops.any((s) => s.isDropoff);

  bool get hasEnoughWalletBalance =>
      paymentMethod != 'wallet' || walletBalance >= orderTotal;

  PlaceOrderState copyWith({
    List<VehicleTypeModel>? vehicleTypes,
    bool? isLoadingVehicles,
    int? selectedVehicleIndex,
    List<VehicleServiceModel>? vehicleServices,
    Map<int, int>? selectedServiceQuantities,
    List<CargoCategoryModel>? cargoCategories,
    List<HandlingInstructionModel>? handlingInstructions,
    List<LookupBandModel>? declaredValueBands,
    List<LookupBandModel>? weightBands,
    List<OrderStopModel>? stops,
    bool? isPriority,
    DateTime? scheduledAt,
    PricingEstimateModel? estimate,
    bool? isEstimating,
    CouponValidationModel? coupon,
    String? couponCode,
    double? walletBalance,
    String? walletCurrency,
    String? paymentMethod,
    int? cashCollectionStopIndex,
    String? contactPhone,
    String? driverNotes,
    String? assignmentStrategy,
    Set<int>? selectedCargoCategoryIds,
    Set<int>? selectedHandlingInstructionIds,
    int? packageCount,
    int? selectedDeclaredValueBandId,
    int? selectedWeightBandId,
    double? declaredValue,
    double? weightKg,
    List<String>? shipmentImagePaths,
    bool? isSubmitting,
    OrderModel? createdOrder,
    String? errorMessage,
    String? successMessage,
    int? governorateId,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearScheduledAt = false,
    bool clearCoupon = false,
    bool clearCreatedOrder = false,
    bool clearSelectedVehicle = false,
    bool clearDeclaredValue = false,
    bool clearWeightKg = false,
    bool clearDeclaredValueBandId = false,
    bool clearWeightBandId = false,
    bool clearCashCollectionStopIndex = false,
    bool clearEstimates = false,
  }) {
    return PlaceOrderState(
      vehicleTypes: vehicleTypes ?? this.vehicleTypes,
      isLoadingVehicles: isLoadingVehicles ?? this.isLoadingVehicles,
      selectedVehicleIndex: clearSelectedVehicle
          ? null
          : (selectedVehicleIndex ?? this.selectedVehicleIndex),
      vehicleServices: vehicleServices ?? this.vehicleServices,
      selectedServiceQuantities:
          selectedServiceQuantities ?? this.selectedServiceQuantities,
      cargoCategories: cargoCategories ?? this.cargoCategories,
      handlingInstructions:
          handlingInstructions ?? this.handlingInstructions,
      declaredValueBands: declaredValueBands ?? this.declaredValueBands,
      weightBands: weightBands ?? this.weightBands,
      stops: stops ?? this.stops,
      isPriority: isPriority ?? this.isPriority,
      scheduledAt: clearScheduledAt ? null : (scheduledAt ?? this.scheduledAt),
      estimate: clearEstimates ? estimate : (estimate ?? this.estimate),
      isEstimating: isEstimating ?? this.isEstimating,
      coupon: clearCoupon ? null : (coupon ?? this.coupon),
      couponCode: clearCoupon ? null : (couponCode ?? this.couponCode),
      walletBalance: walletBalance ?? this.walletBalance,
      walletCurrency: walletCurrency ?? this.walletCurrency,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      cashCollectionStopIndex: clearCashCollectionStopIndex
          ? null
          : (cashCollectionStopIndex ?? this.cashCollectionStopIndex),
      contactPhone: contactPhone ?? this.contactPhone,
      driverNotes: driverNotes ?? this.driverNotes,
      assignmentStrategy: assignmentStrategy ?? this.assignmentStrategy,
      selectedCargoCategoryIds:
          selectedCargoCategoryIds ?? this.selectedCargoCategoryIds,
      selectedHandlingInstructionIds: selectedHandlingInstructionIds ??
          this.selectedHandlingInstructionIds,
      packageCount: packageCount ?? this.packageCount,
      selectedDeclaredValueBandId: clearDeclaredValueBandId
          ? null
          : (selectedDeclaredValueBandId ?? this.selectedDeclaredValueBandId),
      selectedWeightBandId: clearWeightBandId
          ? null
          : (selectedWeightBandId ?? this.selectedWeightBandId),
      declaredValue:
          clearDeclaredValue ? null : (declaredValue ?? this.declaredValue),
      weightKg: clearWeightKg ? null : (weightKg ?? this.weightKg),
      shipmentImagePaths: shipmentImagePaths ?? this.shipmentImagePaths,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdOrder: clearCreatedOrder
          ? null
          : (createdOrder ?? this.createdOrder),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      governorateId: governorateId ?? this.governorateId,
    );
  }

  static String _format(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}

class PlaceOrderCubit extends Cubit<PlaceOrderState> {
  PlaceOrderCubit(this._placeOrderRepo, this._walletRepo)
      : super(const PlaceOrderState());

  final PlaceOrderRepository _placeOrderRepo;
  final WalletRepository _walletRepo;
  int _estimateSeq = 0;
  Timer? _estimateDebounce;

  void clearError() => emit(state.copyWith(clearError: true));
  void clearSuccess() => emit(state.copyWith(clearSuccess: true));

  // ── Step 1: Load vehicle types ──

  Future<void> loadVehicleTypes() async {
    emit(state.copyWith(isLoadingVehicles: true, clearError: true));
    final result = await _placeOrderRepo.getVehicleTypes();
    result.fold(
      (f) => emit(state.copyWith(
        isLoadingVehicles: false,
        errorMessage: f.message,
      )),
      (types) => emit(state.copyWith(
        isLoadingVehicles: false,
        vehicleTypes: types,
      )),
    );
  }

  Future<void> selectVehicle(int index) async {
    final vehicle = state.vehicleTypes[index];
    emit(state.copyWith(
      selectedVehicleIndex: index,
      selectedServiceQuantities: {},
      vehicleServices: [],
    ));

    final result = await _placeOrderRepo.getVehicleServices(vehicle.id);
    result.fold(
      (_) {},
      (services) => emit(state.copyWith(vehicleServices: services)),
    );

    _fireEstimateIfReady();
  }

  // ── Stops ──

  void setStops(List<OrderStopModel> stops, {int? governorateId}) {
    emit(
      state.copyWith(
        stops: stops,
        governorateId: governorateId ?? state.governorateId,
      ),
    );
    _fireEstimateIfReady();
  }

  void setGovernorateId(int governorateId) {
    emit(state.copyWith(governorateId: governorateId));
    _fireEstimateIfReady();
  }

  void addStop(OrderStopModel stop) {
    final newStops = [...state.stops, stop];
    emit(state.copyWith(stops: newStops));
    _fireEstimateIfReady();
  }

  void removeStop(int index) {
    final newStops = [...state.stops]..removeAt(index);
    emit(state.copyWith(stops: newStops));
    _fireEstimateIfReady();
  }

  void updateStop(int index, OrderStopModel stop) {
    final newStops = [...state.stops];
    newStops[index] = stop;
    emit(state.copyWith(stops: newStops));
    _fireEstimateIfReady();
  }

  // ── Step 2: Priority & Scheduling ──

  /// Local UI switch only — both prices are already in [state.estimate].
  void setIsPriority(bool value) {
    emit(state.copyWith(isPriority: value));
    final code = state.couponCode?.trim();
    if (code != null && code.isNotEmpty) {
      unawaited(validateCoupon(code));
    }
  }

  void setScheduledAt(DateTime? date) {
    if (date == null) {
      emit(state.copyWith(clearScheduledAt: true));
    } else {
      emit(state.copyWith(scheduledAt: date));
    }
    _fireEstimateIfReady();
  }

  // ── Step 3: Services ──

  void toggleService(int serviceId, {int quantity = 1}) {
    setServiceQuantity(serviceId, quantity);
  }

  void setServiceQuantity(int serviceId, int quantity) {
    final map = Map<int, int>.from(state.selectedServiceQuantities);
    if (quantity <= 0) {
      map.remove(serviceId);
    } else {
      map[serviceId] = quantity;
    }
    emit(state.copyWith(selectedServiceQuantities: map));
    _fireEstimateIfReady();
  }

  // ── Cargo & bands (Step 3) ──

  Future<void> loadLookups() async {
    final cargoFuture = _placeOrderRepo.getCargoCategories();
    final handlingFuture = _placeOrderRepo.getHandlingInstructions();
    final valueBandsFuture = _placeOrderRepo.getDeclaredValueBands();
    final weightBandsFuture = _placeOrderRepo.getWeightBands();

    final cargoResult = await cargoFuture;
    final handlingResult = await handlingFuture;
    final valueBandsResult = await valueBandsFuture;
    final weightBandsResult = await weightBandsFuture;

    cargoResult.fold(
      (_) {},
      (data) => emit(state.copyWith(cargoCategories: data)),
    );
    handlingResult.fold(
      (_) {},
      (data) => emit(state.copyWith(handlingInstructions: data)),
    );
    valueBandsResult.fold(
      (_) {},
      (data) => emit(state.copyWith(declaredValueBands: data)),
    );
    weightBandsResult.fold(
      (_) {},
      (data) => emit(state.copyWith(weightBands: data)),
    );
  }

  void toggleCargoCategory(int id) {
    final set = Set<int>.from(state.selectedCargoCategoryIds);
    if (set.contains(id)) {
      set.remove(id);
    } else {
      set.add(id);
    }
    emit(state.copyWith(selectedCargoCategoryIds: set));
  }

  void toggleHandlingInstruction(int id) {
    final set = Set<int>.from(state.selectedHandlingInstructionIds);
    if (set.contains(id)) {
      set.remove(id);
    } else {
      set.add(id);
    }
    emit(state.copyWith(selectedHandlingInstructionIds: set));
  }

  void setPackageCount(int count) =>
      emit(state.copyWith(packageCount: count));

  void setDeclaredValueBandId(int? id) => emit(
        state.copyWith(
          selectedDeclaredValueBandId: id,
          clearDeclaredValueBandId: id == null,
        ),
      );

  void setWeightBandId(int? id) => emit(
        state.copyWith(
          selectedWeightBandId: id,
          clearWeightBandId: id == null,
        ),
      );

  void setDeclaredValue(double? value) => emit(
        state.copyWith(
          declaredValue: value,
          clearDeclaredValue: value == null,
        ),
      );

  void setWeightKg(double? value) => emit(
        state.copyWith(
          weightKg: value,
          clearWeightKg: value == null,
        ),
      );

  void addShipmentImage(String path) => emit(
        state.copyWith(
          shipmentImagePaths: [...state.shipmentImagePaths, path],
        ),
      );

  void removeShipmentImage(int index) {
    final paths = [...state.shipmentImagePaths]..removeAt(index);
    emit(state.copyWith(shipmentImagePaths: paths));
  }

  // ── Step 4: Coupon ──

  Future<void> validateCoupon(String code) async {
    if (state.activeEstimate == null) return;
    emit(state.copyWith(clearError: true, clearCoupon: true));
    final result = await _placeOrderRepo.validateCoupon(
      code: code,
      subtotal: state.activeEstimate!.subtotal,
    );
    result.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (validation) => emit(state.copyWith(
        coupon: validation,
        couponCode: code,
        successMessage: 'تم تطبيق الكوبون بنجاح',
      )),
    );
  }

  void clearCoupon() => emit(state.copyWith(clearCoupon: true));

  // ── Step 5: Wallet ──

  Future<void> loadWalletBalance() async {
    final result = await _walletRepo.getWallet();
    result.fold(
      (_) {},
      (wallet) {
        final balance = double.tryParse(wallet.balance) ?? 0;
        emit(state.copyWith(
          walletBalance: balance,
          walletCurrency: wallet.currency,
        ));
      },
    );
  }

  // ── More Details fields ──

  void setPaymentMethod(String method) =>
      emit(state.copyWith(paymentMethod: method));
  void setCashCollectionStopIndex(int? index) => emit(
      state.copyWith(
        cashCollectionStopIndex: index,
        clearCashCollectionStopIndex: index == null,
      ));
  void setContactPhone(String phone) =>
      emit(state.copyWith(contactPhone: phone));
  void setDriverNotes(String notes) =>
      emit(state.copyWith(driverNotes: notes));
  void setAssignmentStrategy(String strategy) =>
      emit(state.copyWith(assignmentStrategy: strategy));

  // ── Pricing estimate ──

  void _fireEstimateIfReady() {
    if (!state.canEstimate) return;
    _estimateDebounce?.cancel();
    _estimateDebounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(fetchEstimate());
    });
  }

  Future<void> fetchEstimate() async {
    if (!state.canEstimate) return;
    final seq = ++_estimateSeq;
    final previousEstimate = state.estimate;
    emit(state.copyWith(isEstimating: true, clearError: true));

    final stopsJson = [
      for (final stop in state.stops) stop.toEstimateJson(),
    ];
    final servicesJson = state.selectedServiceQuantities.entries
        .map((e) => {'service_id': e.key, 'quantity': e.value})
        .toList();

    final body = <String, dynamic>{
      'vehicle_type_id': state.selectedVehicle!.id,
      'governorate_id': state.governorateId,
      'stops': stopsJson,
      if (servicesJson.isNotEmpty) 'services': servicesJson,
      if (state.scheduledAt != null)
        'scheduled_at': _formatScheduledAt(state.scheduledAt!),
    };

    final result = await _placeOrderRepo.getEstimate(body);
    if (seq != _estimateSeq) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          isEstimating: false,
          estimate: previousEstimate,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(
        state.copyWith(
          isEstimating: false,
          estimate: data,
          clearError: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _estimateDebounce?.cancel();
    return super.close();
  }

  // ── Step 6: Place order ──

  Future<void> placeOrder() async {
    if (state.scheduledAt != null) {
      final now = DateTime.now();
      final minAllowed = now.add(const Duration(minutes: 30));
      final maxAllowed = now.add(const Duration(days: 30));
      if (state.scheduledAt!.isBefore(minAllowed)) {
        emit(
          state.copyWith(
            errorMessage:
                'يجب جدولة الطلب قبل 30 دقيقة على الأقل من الوقت الحالي',
          ),
        );
        return;
      }
      if (state.scheduledAt!.isAfter(maxAllowed)) {
        emit(
          state.copyWith(
            errorMessage: 'لا يمكن جدولة الطلب لأكثر من 30 يوماً مقدماً',
          ),
        );
        return;
      }
    }

    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearCreatedOrder: true,
    ));

    final formData = FormData();

    formData.fields.addAll([
      MapEntry('vehicle_type_id', state.selectedVehicle!.id.toString()),
      MapEntry('governorate_id', state.governorateId.toString()),
      MapEntry(
        'delivery_type',
        state.isPriority ? 'priority' : 'regular',
      ),
      MapEntry('contact_phone', state.contactPhone),
      MapEntry('payment_method', state.paymentMethod),
      MapEntry('assignment_strategy', state.assignmentStrategy),
    ]);

    if (state.driverNotes.isNotEmpty) {
      formData.fields.add(MapEntry('notes', state.driverNotes));
    }

    if (state.couponCode != null && state.couponCode!.isNotEmpty) {
      formData.fields.add(MapEntry('coupon_code', state.couponCode!));
    }

    if (state.scheduledAt != null) {
      formData.fields.add(
        MapEntry(
          'scheduled_at',
          _formatScheduledAt(state.scheduledAt!),
        ),
      );
    }

    if (state.cashCollectionStopIndex != null) {
      formData.fields.add(
        MapEntry(
          'cash_collection_stop_index',
          state.cashCollectionStopIndex.toString(),
        ),
      );
    }

    // Stops
    for (var i = 0; i < state.stops.length; i++) {
      final stop = state.stops[i];
      formData.fields.add(MapEntry('stops[$i][stop_type]', stop.stopType));
      if (stop.savedAddressId != null) {
        formData.fields.add(
          MapEntry(
            'stops[$i][saved_address_id]',
            stop.savedAddressId.toString(),
          ),
        );
        final formatted = stop.formattedAddress?.trim();
        if (formatted != null && formatted.isNotEmpty) {
          formData.fields.add(
            MapEntry('stops[$i][formatted_address]', formatted),
          );
        }
      } else {
        formData.fields.add(
          MapEntry('stops[$i][latitude]', (stop.latitude ?? 0).toString()),
        );
        formData.fields.add(
          MapEntry('stops[$i][longitude]', (stop.longitude ?? 0).toString()),
        );
        formData.fields.add(
          MapEntry(
            'stops[$i][formatted_address]',
            (stop.formattedAddress ?? '').trim(),
          ),
        );
      }

      final contactName = stop.contactName?.trim();
      final contactPhone = stop.contactPhone?.trim();
      formData.fields.add(
        MapEntry(
          'stops[$i][contact_name]',
          (contactName != null && contactName.isNotEmpty)
              ? contactName
              : 'عميل',
        ),
      );
      formData.fields.add(
        MapEntry(
          'stops[$i][contact_phone]',
          (contactPhone != null && contactPhone.isNotEmpty)
              ? contactPhone
              : state.contactPhone,
        ),
      );
      if (stop.additionalDetails != null &&
          stop.additionalDetails!.isNotEmpty) {
        formData.fields.add(
          MapEntry('stops[$i][additional_details]', stop.additionalDetails!),
        );
      }
    }

    // Services
    var serviceIndex = 0;
    for (final entry in state.selectedServiceQuantities.entries) {
      formData.fields.add(
        MapEntry('services[$serviceIndex][service_id]', entry.key.toString()),
      );
      formData.fields.add(
        MapEntry(
          'services[$serviceIndex][quantity]',
          entry.value.toString(),
        ),
      );
      serviceIndex++;
    }

    // Cargo categories
    for (final id in state.selectedCargoCategoryIds) {
      formData.fields.add(MapEntry('cargo_category_ids[]', id.toString()));
    }

    // Handling instructions
    for (final id in state.selectedHandlingInstructionIds) {
      formData.fields.add(
        MapEntry('handling_instruction_ids[]', id.toString()),
      );
    }

    if (state.packageCount > 0) {
      formData.fields.add(
        MapEntry('package_count', state.packageCount.toString()),
      );
    }
    if (state.selectedDeclaredValueBandId != null) {
      formData.fields.add(
        MapEntry(
          'declared_value_band_id',
          state.selectedDeclaredValueBandId.toString(),
        ),
      );
    }
    if (state.selectedWeightBandId != null) {
      formData.fields.add(
        MapEntry(
          'weight_band_id',
          state.selectedWeightBandId.toString(),
        ),
      );
    }

    // Shipment images
    for (final path in state.shipmentImagePaths) {
      formData.files.add(
        MapEntry(
          'shipment_images[]',
          await MultipartFile.fromFile(path),
        ),
      );
    }

    final result = await _placeOrderRepo.createOrder(formData);
    result.fold(
      (f) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: f.message,
      )),
      (order) => emit(state.copyWith(
        isSubmitting: false,
        createdOrder: order,
        successMessage: 'تم إنشاء الطلب بنجاح.',
      )),
    );
  }

  /// Reset the cubit to a fresh state while keeping lookups loaded.
  void reset() {
    emit(PlaceOrderState(
      vehicleTypes: state.vehicleTypes,
      cargoCategories: state.cargoCategories,
      handlingInstructions: state.handlingInstructions,
      declaredValueBands: state.declaredValueBands,
      weightBands: state.weightBands,
    ));
  }
}

String _formatScheduledAt(DateTime date) {
  final local = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)} '
      '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
}
