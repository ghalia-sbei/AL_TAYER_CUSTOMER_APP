import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/stop_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_service_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/repositories/place_order_repository.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/edit_order_args.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditOrderState {
  const EditOrderState({
    required this.orderId,
    this.order,
    this.stops = const [],
    this.availableServices = const [],
    this.selectedServiceQuantities = const {},
    this.notes = '',
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
    this.successMessage,
  });

  final int orderId;
  final OrderModel? order;
  final List<OrderStopModel> stops;
  final List<VehicleServiceModel> availableServices;
  final Map<int, int> selectedServiceQuantities;
  final String notes;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final String? successMessage;

  String? get pickupLabel {
    final pickup = stops.where((s) => s.isPickup).firstOrNull;
    final address = pickup?.displayAddress.trim() ?? '';
    return address.isEmpty ? null : address;
  }

  String? get dropoffLabel {
    final dropoff = stops.where((s) => s.isDropoff).firstOrNull;
    final address = dropoff?.displayAddress.trim() ?? '';
    return address.isEmpty ? null : address;
  }

  List<String> get midStopLabels => stops
      .where((s) => s.isIntermediate)
      .map((s) => s.displayAddress.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  int get midStopCount => stops.where((s) => s.isIntermediate).length;

  EditOrderState copyWith({
    OrderModel? order,
    List<OrderStopModel>? stops,
    List<VehicleServiceModel>? availableServices,
    Map<int, int>? selectedServiceQuantities,
    String? notes,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return EditOrderState(
      orderId: orderId,
      order: order ?? this.order,
      stops: stops ?? this.stops,
      availableServices: availableServices ?? this.availableServices,
      selectedServiceQuantities:
          selectedServiceQuantities ?? this.selectedServiceQuantities,
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class EditOrderCubit extends Cubit<EditOrderState> {
  EditOrderCubit({
    required EditOrderArgs args,
    required OrdersRepository ordersRepository,
    required PlaceOrderRepository placeOrderRepository,
    required AuthSessionService authSessionService,
  })  : _ordersRepository = ordersRepository,
        _placeOrderRepository = placeOrderRepository,
        _authSessionService = authSessionService,
        super(EditOrderState(orderId: args.orderId));

  static const maxMidStops = 5;

  final OrdersRepository _ordersRepository;
  final PlaceOrderRepository _placeOrderRepository;
  final AuthSessionService _authSessionService;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _ordersRepository.getOrder(state.orderId);
    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          ),
        );
      },
      (order) async {
        final stops = order.stops.map(_toEditableStop).toList();
        final quantities = _quantitiesFromOrder(order);
        final notes = order.stops
                .where((s) => s.isPickup)
                .map((s) => s.additionalDetails?.trim() ?? '')
                .firstOrNull ??
            '';

        emit(
          state.copyWith(
            isLoading: false,
            order: order,
            stops: stops,
            selectedServiceQuantities: quantities,
            notes: notes,
          ),
        );

        final vehicleTypeId = _asInt(order.vehicleType?['id']);
        if (vehicleTypeId != null) {
          final servicesResult =
              await _placeOrderRepository.getVehicleServices(vehicleTypeId);
          servicesResult.fold(
            (_) {},
            (services) => emit(state.copyWith(availableServices: services)),
          );
        }
      },
    );
  }

  void setNotes(String notes) {
    emit(state.copyWith(notes: notes));
  }

  void setStopAt({
    required int index,
    required OrderStopModel stop,
  }) {
    if (index < 0 || index >= state.stops.length) return;
    final next = List<OrderStopModel>.from(state.stops);
    next[index] = stop;
    emit(state.copyWith(stops: _normalizeStopTypes(next)));
  }

  void addIntermediateStop(OrderStopModel stop) {
    if (state.midStopCount >= maxMidStops) return;
    final next = List<OrderStopModel>.from(state.stops);
    final dropoffIndex = next.indexWhere((s) => s.isDropoff);
    final insertAt = dropoffIndex >= 0 ? dropoffIndex : next.length;
    next.insert(insertAt, stop.copyWith(stopType: 'intermediate'));
    emit(state.copyWith(stops: _normalizeStopTypes(next)));
  }

  void removeIntermediateAt(int midIndex) {
    final intermediates = state.stops
        .asMap()
        .entries
        .where((e) => e.value.isIntermediate)
        .toList();
    if (midIndex < 0 || midIndex >= intermediates.length) return;
    final removeIndex = intermediates[midIndex].key;
    final next = List<OrderStopModel>.from(state.stops)..removeAt(removeIndex);
    emit(state.copyWith(stops: _normalizeStopTypes(next)));
  }

  void toggleService(int serviceId, {required int quantity}) {
    final map = Map<int, int>.from(state.selectedServiceQuantities);
    if (quantity <= 0) {
      map.remove(serviceId);
    } else {
      map[serviceId] = quantity;
    }
    emit(state.copyWith(selectedServiceQuantities: map));
  }

  Future<void> save() async {
    if (state.isSaving) return;

    final pickup = state.stops.where((s) => s.isPickup).firstOrNull;
    final dropoff = state.stops.where((s) => s.isDropoff).firstOrNull;
    if (pickup == null || dropoff == null) {
      emit(
        state.copyWith(
          errorMessage: 'لازم تحدد نقطة التعبئة ونقطة التسليم.',
        ),
      );
      return;
    }

    final defaultName = _defaultContactName();
    final defaultPhone = _defaultContactPhone();
    final notes = state.notes.trim();

    final stopsPayload = state.stops.map((stop) {
      final withContacts = stop.copyWith(
        contactName: (stop.contactName?.trim().isNotEmpty ?? false)
            ? stop.contactName
            : defaultName,
        contactPhone: (stop.contactPhone?.trim().isNotEmpty ?? false)
            ? stop.contactPhone
            : defaultPhone,
        additionalDetails: stop.isPickup
            ? (notes.isEmpty ? null : notes)
            : stop.additionalDetails,
      );
      return withContacts.toJson();
    }).toList();

    final servicesPayload = state.selectedServiceQuantities.entries
        .map(
          (e) => {
            'service_id': e.key,
            'quantity': e.value,
          },
        )
        .toList();

    emit(state.copyWith(isSaving: true, clearError: true, clearSuccess: true));
    final result = await _ordersRepository.editOrder(
      state.orderId,
      stops: stopsPayload,
      services: servicesPayload,
    );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          isSaving: false,
          errorMessage: failure.message,
        ),
      ),
      (message) => emit(
        state.copyWith(
          isSaving: false,
          successMessage: message,
        ),
      ),
    );
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  OrderStopModel _toEditableStop(OrderStopResponseModel stop) {
    return OrderStopModel(
      stopType: stop.stopType,
      latitude: stop.latitude,
      longitude: stop.longitude,
      formattedAddress: stop.formattedAddress,
      contactName: stop.contactName,
      contactPhone: stop.contactPhone,
      additionalDetails: stop.additionalDetails,
    );
  }

  Map<int, int> _quantitiesFromOrder(OrderModel order) {
    final map = <int, int>{};
    for (final raw in order.services) {
      final id = _asInt(raw['service_id']) ?? _asInt(raw['id']);
      final quantity = _asInt(raw['quantity']) ?? 1;
      if (id != null && quantity > 0) {
        map[id] = quantity;
      }
    }
    return map;
  }

  List<OrderStopModel> _normalizeStopTypes(List<OrderStopModel> stops) {
    if (stops.isEmpty) return stops;
    final next = <OrderStopModel>[];
    for (var i = 0; i < stops.length; i++) {
      final type = i == 0
          ? 'pickup'
          : i == stops.length - 1
              ? 'dropoff'
              : 'intermediate';
      next.add(stops[i].copyWith(stopType: type));
    }
    return next;
  }

  String _defaultContactName() {
    final user = _authSessionService.currentUser;
    final name = user?.fullName.trim() ?? '';
    return name.isEmpty ? 'عميل' : name;
  }

  String _defaultContactPhone() {
    final phone = _authSessionService.currentUser?.phoneNumber?.trim() ?? '';
    return phone.isEmpty ? '+963900000000' : phone;
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
