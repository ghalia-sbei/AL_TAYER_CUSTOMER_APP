import 'dart:async';

import 'package:al_tayer_customer_app/core/realtime/reverb_realtime_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/customer_profile_service.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/driver_location_updated_event.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/order_driver_cancelled_retrying_event.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/order_status_changed_event.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/order_stop_updated_event.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TrackingOrderState {
  const TrackingOrderState({
    required this.status,
    this.orderId,
    this.driverId,
    this.driverName,
    this.driverAvatarUrl,
    this.driverPhone,
    this.driverVehicleLabel,
    this.driverRating,
    this.order,
    this.driverLatLng,
    this.isLoadingOrder = false,
    this.errorMessage,
    this.mapSnackbarMessage,
    this.canceledReason = CanceledReason.userCanceled,
    this.pendingPickupPhase = PendingPickupPhase.onTheWay,
    this.pendingDeliveryPhase = PendingDeliveryPhase.onTheWay,
  });

  final TrackingOrderStatus status;
  final int? orderId;
  final int? driverId;
  final String? driverName;
  final String? driverAvatarUrl;
  final String? driverPhone;
  final String? driverVehicleLabel;
  final double? driverRating;
  final OrderModel? order;
  final LatLng? driverLatLng;
  final bool isLoadingOrder;
  final String? errorMessage;
  final String? mapSnackbarMessage;
  final CanceledReason canceledReason;
  final PendingPickupPhase pendingPickupPhase;
  final PendingDeliveryPhase pendingDeliveryPhase;

  TrackingOrderState copyWith({
    TrackingOrderStatus? status,
    int? orderId,
    int? driverId,
    String? driverName,
    String? driverAvatarUrl,
    String? driverPhone,
    String? driverVehicleLabel,
    double? driverRating,
    OrderModel? order,
    LatLng? driverLatLng,
    bool? isLoadingOrder,
    String? errorMessage,
    String? mapSnackbarMessage,
    CanceledReason? canceledReason,
    PendingPickupPhase? pendingPickupPhase,
    PendingDeliveryPhase? pendingDeliveryPhase,
    bool clearError = false,
    bool clearMapSnackbar = false,
    bool clearDriverLatLng = false,
    bool clearDriver = false,
    bool replaceDriverProfile = false,
  }) {
    return TrackingOrderState(
      status: status ?? this.status,
      orderId: orderId ?? this.orderId,
      driverId: clearDriver ? null : (driverId ?? this.driverId),
      driverName: clearDriver
          ? null
          : (replaceDriverProfile ? driverName : (driverName ?? this.driverName)),
      driverAvatarUrl: clearDriver
          ? null
          : (replaceDriverProfile
              ? driverAvatarUrl
              : (driverAvatarUrl ?? this.driverAvatarUrl)),
      driverPhone: clearDriver
          ? null
          : (replaceDriverProfile
              ? driverPhone
              : (driverPhone ?? this.driverPhone)),
      driverVehicleLabel: clearDriver
          ? null
          : (replaceDriverProfile
              ? driverVehicleLabel
              : (driverVehicleLabel ?? this.driverVehicleLabel)),
      driverRating: clearDriver
          ? null
          : (replaceDriverProfile
              ? driverRating
              : (driverRating ?? this.driverRating)),
      order: order ?? this.order,
      driverLatLng:
          clearDriverLatLng ? null : (driverLatLng ?? this.driverLatLng),
      isLoadingOrder: isLoadingOrder ?? this.isLoadingOrder,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      mapSnackbarMessage: clearMapSnackbar
          ? null
          : (mapSnackbarMessage ?? this.mapSnackbarMessage),
      canceledReason: canceledReason ?? this.canceledReason,
      pendingPickupPhase: pendingPickupPhase ?? this.pendingPickupPhase,
      pendingDeliveryPhase: pendingDeliveryPhase ?? this.pendingDeliveryPhase,
    );
  }
}

class TrackingOrderCubit extends Cubit<TrackingOrderState> {
  TrackingOrderCubit({
    required OrdersRepository ordersRepository,
    required AuthSessionService authSessionService,
    required CustomerProfileService customerProfileService,
    required ReverbRealtimeService reverbRealtimeService,
    required TrackingOrderArgs args,
  })  : _ordersRepository = ordersRepository,
        _authSessionService = authSessionService,
        _customerProfileService = customerProfileService,
        _reverb = reverbRealtimeService,
        super(
          TrackingOrderState(
            status: args.status,
            orderId: args.orderId,
            driverId: args.driverId,
            driverName: args.driverName,
            driverAvatarUrl: args.driverAvatarUrl,
            canceledReason: args.canceledReason,
            pendingPickupPhase: args.pendingPickupPhase,
            pendingDeliveryPhase: args.pendingDeliveryPhase,
            mapSnackbarMessage: args.mapSnackbarMessage,
          ),
        );

  static const _pollInterval = Duration(seconds: 8);

  final OrdersRepository _ordersRepository;
  final AuthSessionService _authSessionService;
  final CustomerProfileService _customerProfileService;
  final ReverbRealtimeService _reverb;

  StreamSubscription<DriverLocationUpdatedEvent>? _locationSubs;
  StreamSubscription<OrderStatusChangedEvent>? _statusSubs;
  StreamSubscription<OrderStopUpdatedEvent>? _stopSubs;
  StreamSubscription<OrderDriverCancelledRetryingEvent>? _retrySubs;
  Timer? _pollTimer;
  bool _retainedRealtime = false;

  Future<void> start() async {
    // Connect realtime ASAP so we don't miss events during the first HTTP load.
    unawaited(_startRealtime());
    await refreshOrder();
    _startPolling();
  }

  Future<void> refreshOrder({bool silent = false}) async {
    final orderId = state.orderId;
    if (orderId == null) return;

    if (!silent) {
      emit(state.copyWith(isLoadingOrder: true, clearError: true));
    }

    final result = await _ordersRepository.getOrder(orderId);
    if (isClosed) return;

    result.fold(
      (failure) {
        if (silent) return;
        emit(
          state.copyWith(
            isLoadingOrder: false,
            errorMessage: failure.message,
          ),
        );
      },
      (order) {
        final mapped = TrackingOrderStatusX.fromApiStatus(order.status);
        emit(
          state.copyWith(
            isLoadingOrder: false,
            order: order,
            status: mapped,
            driverId: order.driverId ?? state.driverId,
            driverName: order.driverName ?? state.driverName,
            driverAvatarUrl: order.driverAvatarUrl ?? state.driverAvatarUrl,
            driverPhone: order.driverPhone ?? state.driverPhone,
            driverVehicleLabel:
                order.driverVehicleLabel ?? state.driverVehicleLabel,
            driverRating: order.driverRating ?? state.driverRating,
            clearDriverLatLng: mapped == TrackingOrderStatus.canceled ||
                mapped == TrackingOrderStatus.completed,
          ),
        );
        if (_isTerminal(mapped)) {
          _stopPolling();
        }
      },
    );
  }

  void _startPolling() {
    _pollTimer?.cancel();
    if (_isTerminal(state.status)) return;
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      if (isClosed || _isTerminal(state.status)) {
        _stopPolling();
        return;
      }
      unawaited(refreshOrder(silent: true));
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  static bool _isTerminal(TrackingOrderStatus status) {
    return status == TrackingOrderStatus.completed ||
        status == TrackingOrderStatus.canceled ||
        status == TrackingOrderStatus.orderRejected ||
        status == TrackingOrderStatus.noDriverFound;
  }

  Future<int?> _resolveCustomerId() async {
    final existing = _authSessionService.currentUser?.id;
    if (existing != null && existing > 0) {
      debugPrint('Reverb: using session customer id=$existing');
      return existing;
    }

    // Session may be from an older login before `user.id` was stored.
    await _customerProfileService.ensureProfileLoaded(force: true);
    final resolved = _authSessionService.currentUser?.id;
    debugPrint(
      resolved == null || resolved <= 0
          ? 'Reverb: customer id still missing after profile refresh'
          : 'Reverb: customer id=$resolved after profile refresh',
    );
    return resolved;
  }

  Future<void> _startRealtime() async {
    final customerId = await _resolveCustomerId();
    if (customerId == null || customerId <= 0) {
      debugPrint(
        'Reverb: customer id missing — live events disabled; '
        'polling will keep status in sync.',
      );
      return;
    }
    if (isClosed) return;

    await _locationSubs?.cancel();
    await _statusSubs?.cancel();
    await _stopSubs?.cancel();
    await _retrySubs?.cancel();

    _locationSubs = _reverb.driverLocationUpdates.listen(_onLocationUpdate);
    _statusSubs = _reverb.orderStatusChanges.listen(_onStatusChanged);
    _stopSubs = _reverb.orderStopUpdates.listen(_onStopUpdated);
    _retrySubs =
        _reverb.driverCancelledRetrying.listen(_onDriverCancelledRetrying);

    await _reverb.retain(customerId);
    _retainedRealtime = true;
  }

  void _onLocationUpdate(DriverLocationUpdatedEvent event) {
    if (!_isCurrentOrder(event.orderId)) return;

    final expectedDriverId = state.driverId;
    if (expectedDriverId != null &&
        expectedDriverId > 0 &&
        event.driverId != expectedDriverId) {
      return;
    }

    emit(
      state.copyWith(
        driverId: expectedDriverId ?? event.driverId,
        driverLatLng: LatLng(event.latitude, event.longitude),
      ),
    );
  }

  void _onStatusChanged(OrderStatusChangedEvent event) {
    if (!_isCurrentOrder(event.orderId)) return;

    final mapped = TrackingOrderStatusX.fromApiStatus(event.status);
    final driver = event.driver;
    final hasDriverPayload =
        driver != null && driver.fullName.trim().isNotEmpty;

    // Note (backend bug, immediate orders): accept may emit
    // `driver_en_route_to_pickup` twice instead of `driver_assigned` then
    // `driver_en_route_to_pickup`. UI must not depend on seeing
    // `driver_assigned` first — `driver_en_route_to_pickup` alone is enough.
    final needsDriverRefresh = mapped.showsDriverCard &&
        !hasDriverPayload &&
        ((state.driverName ?? '').isEmpty);

    emit(
      state.copyWith(
        status: mapped,
        replaceDriverProfile: hasDriverPayload,
        driverName: hasDriverPayload ? driver.fullName : null,
        driverAvatarUrl: hasDriverPayload ? driver.avatarUrl : null,
        driverPhone: hasDriverPayload ? driver.driverNumber : null,
        driverVehicleLabel: hasDriverPayload ? driver.vehicleType : null,
        driverRating: hasDriverPayload ? driver.averageRating : null,
        pendingPickupPhase: mapped == TrackingOrderStatus.driverEnRouteToPickup
            ? state.pendingPickupPhase
            : PendingPickupPhase.onTheWay,
        pendingDeliveryPhase: mapped == TrackingOrderStatus.outForDelivery
            ? state.pendingDeliveryPhase
            : PendingDeliveryPhase.onTheWay,
        clearDriverLatLng: mapped == TrackingOrderStatus.canceled ||
            mapped == TrackingOrderStatus.completed ||
            mapped == TrackingOrderStatus.searchingForDriver,
        clearDriver: mapped == TrackingOrderStatus.searchingForDriver ||
            mapped == TrackingOrderStatus.canceled,
      ),
    );

    if (_isTerminal(mapped)) {
      _stopPolling();
    }

    if (needsDriverRefresh) {
      unawaited(refreshOrder(silent: true));
    }
  }

  void _onStopUpdated(OrderStopUpdatedEvent event) {
    if (!_isCurrentOrder(event.orderId)) return;

    if (event.isPickup && event.isArrived) {
      emit(
        state.copyWith(
          status: TrackingOrderStatus.driverEnRouteToPickup,
          pendingPickupPhase: PendingPickupPhase.loading,
        ),
      );
      return;
    }

    if (event.isDropoff && event.isArrived) {
      emit(
        state.copyWith(
          status: TrackingOrderStatus.outForDelivery,
          pendingDeliveryPhase: PendingDeliveryPhase.unloading,
        ),
      );
      return;
    }

    // `completed` on a stop is paired with a following `order.status.changed`.
  }

  void _onDriverCancelledRetrying(OrderDriverCancelledRetryingEvent event) {
    if (!_isCurrentOrder(event.orderId)) return;

    final name = event.driverName.trim();
    final message = name.isEmpty
        ? 'السائق ألغى الطلب، عم ندور على سائق تاني'
        : 'السائق $name ألغى الطلب، عم ندور على سائق تاني';

    emit(
      state.copyWith(
        status: TrackingOrderStatus.searchingForDriver,
        pendingPickupPhase: PendingPickupPhase.onTheWay,
        pendingDeliveryPhase: PendingDeliveryPhase.onTheWay,
        mapSnackbarMessage: message,
        clearDriver: true,
        clearDriverLatLng: true,
      ),
    );
  }

  bool _isCurrentOrder(int orderId) {
    final current = state.orderId;
    return current != null && orderId == current;
  }

  void setStatus(TrackingOrderStatus status) {
    emit(state.copyWith(status: status));
  }

  void setCanceled({
    CanceledReason reason = CanceledReason.userCanceled,
  }) {
    _stopPolling();
    emit(
      state.copyWith(
        status: TrackingOrderStatus.canceled,
        canceledReason: reason,
        clearMapSnackbar: true,
        clearDriverLatLng: true,
      ),
    );
  }

  void clearMapSnackbar() {
    emit(state.copyWith(clearMapSnackbar: true));
  }

  @override
  Future<void> close() async {
    _stopPolling();
    await _locationSubs?.cancel();
    await _statusSubs?.cancel();
    await _stopSubs?.cancel();
    await _retrySubs?.cancel();
    if (_retainedRealtime) {
      await _reverb.release();
      _retainedRealtime = false;
    }
    return super.close();
  }
}
