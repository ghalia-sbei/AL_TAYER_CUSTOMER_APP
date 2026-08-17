import 'dart:async';

import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/side_bar.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/customer_profile_service.dart';
import 'package:al_tayer_customer_app/features/home/presentation/models/home_args.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/additional_services_section.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/order_type_sheet.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/points_card.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/time_sheet.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/vehicle_card.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/select_location_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/selected_location_result.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/view_models/notifications/notifications_cubit.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/my_order_card.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_service_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/stop_model.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/view_models/place_order/place_order_cubit.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/view_models/referral/referral_cubit.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/view_models/referral/referral_state.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, this.args = const HomeArgs()});

  final HomeArgs args;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AuthRepository _authRepository = getIt<AuthRepository>();
  final CustomerProfileService _customerProfileService =
      getIt<CustomerProfileService>();
  final PageController _activeOrdersController = PageController();
  bool _isLoggingOut = false;
  PointsCardState _pointsCardState = PointsCardState.defaultState;
  String? _scheduledDateLabel;
  String? _scheduledTimeLabel;
  late bool _showActiveOrder;
  var _activeOrderIndex = 0;
  List<OrderModel> _activeOrders = const [];
  bool _isOpeningOrderType = false;
  SelectedLocationResult? _pickup;
  SelectedLocationResult? _dropoff;
  final List<SelectedLocationResult> _midStops = [];

  static const _maxMidStops = 5;

  bool get _locationsLocked => widget.args.lockLocations;
  bool get _scheduleLocked => widget.args.lockSchedule;

  PlaceOrderCubit get _cubit => getIt<PlaceOrderCubit>();

  @override
  void initState() {
    super.initState();
    _showActiveOrder = widget.args.showActiveOrder;
    final createdOrder = _cubit.state.createdOrder;
    if (_showActiveOrder && createdOrder != null) {
      _activeOrders = [createdOrder];
      // Clear the place-order draft so PointsCard is ready for a new order.
      _cubit.reset();
    } else {
      _hydrateFromCubit();
    }
    _cubit.loadVehicleTypes();
    _cubit.loadLookups();
    unawaited(getIt<ReferralCubit>().ensureLoaded());
    unawaited(getIt<NotificationsCubit>().refreshUnreadCount());
    unawaited(_loadActiveOrders());
  }

  @override
  void dispose() {
    _activeOrdersController.dispose();
    super.dispose();
  }

  Future<void> _loadActiveOrders() async {
    final repo = getIt<OrdersRepository>();
    final result = await repo.listOrders(
      tab: 'all',
      page: 1,
      perPage: 20,
    );
    if (!mounted) return;

    final candidates = <OrderModel>[];
    final seenIds = <int>{};

    void consider(OrderModel order) {
      if (!_isActiveHomeOrder(order.status)) return;
      if (!seenIds.add(order.id)) return;
      candidates.add(order);
    }

    for (final order in _activeOrders) {
      consider(order);
    }

    result.fold(
      (_) {},
      (page) {
        for (final order in page.orders) {
          consider(order);
        }
      },
    );

    // Detail GET is customer-scoped: skip any order the user cannot access.
    final verified = <OrderModel>[];
    for (final order in candidates) {
      final detail = await repo.getOrder(order.id);
      if (!mounted) return;
      detail.fold(
        (_) {},
        (full) {
          if (_isActiveHomeOrder(full.status)) {
            verified.add(full);
          }
        },
      );
    }

    if (!mounted) return;
    setState(() {
      _activeOrders = verified;
      _showActiveOrder = verified.isNotEmpty;
      if (_activeOrderIndex >= _activeOrders.length) {
        _activeOrderIndex = 0;
      }
    });
  }

  static bool _isActiveHomeOrder(String status) {
    switch (status.trim().toLowerCase()) {
      case 'completed':
      case 'cancelled':
      case 'canceled':
        return false;
      default:
        return true;
    }
  }

  void _hydrateFromCubit() {
    final cubitState = _cubit.state;
    for (final stop in cubitState.stops) {
      final result = SelectedLocationResult.fromStop(stop);
      if (stop.isPickup) {
        _pickup = result;
      } else if (stop.isDropoff) {
        _dropoff = result;
      } else {
        _midStops.add(result);
      }
    }
    final scheduledAt = cubitState.scheduledAt;
    if (scheduledAt != null) {
      _pointsCardState = PointsCardState.later;
      _scheduledDateLabel = _formatDate(scheduledAt);
      _scheduledTimeLabel = _formatTime(scheduledAt);
    }
  }

  @override
  void didUpdateWidget(covariant HomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.args.showActiveOrder != widget.args.showActiveOrder) {
      _showActiveOrder = widget.args.showActiveOrder;
      final createdOrder = _cubit.state.createdOrder;
      if (_showActiveOrder && createdOrder != null && _activeOrders.isEmpty) {
        _activeOrders = [createdOrder];
      }
    }
  }

  void _openActiveOrder(OrderModel order) {
    context.pushNamed(
      RouteNames.trackingOrder,
      extra: TrackingOrderArgs(
        orderId: order.id,
        status: TrackingOrderStatusX.fromApiStatus(order.status),
      ),
    );
  }

  Widget _buildActiveOrdersSection() {
    if (!_showActiveOrder || _activeOrders.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'جارية الآن',
          style: AppTextStyles.arabicBold22.copyWith(
            color: AppColors.gray950,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _activeOrdersController,
            itemCount: _activeOrders.length,
            onPageChanged: (index) {
              setState(() => _activeOrderIndex = index);
            },
            itemBuilder: (context, index) {
              final order = _activeOrders[index];
              final status =
                  TrackingOrderStatusX.fromApiStatus(order.status);
              final pickupAddress = order.pickupAddress;
              final dropoffAddress = order.dropoffAddress;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: MyOrderCard(
                  type: MyOrderCardType.forHome,
                  pickupTitle: 'نقطة التعبئة',
                  pickupSubtitle:
                      pickupAddress.isNotEmpty ? pickupAddress : '—',
                  deliveryTitle: 'نقطة التسليم الأخيرة',
                  deliverySubtitle:
                      dropoffAddress.isNotEmpty ? dropoffAddress : '—',
                  midStopsCount:
                      order.midStopsCount > 0 ? order.midStopsCount : null,
                  priceLabel: order.financial?.finalPriceLabel ?? '',
                  vehicleLabel: order.vehicleName.isNotEmpty
                      ? order.vehicleName
                      : 'مركبة',
                  vehicleIconAsset: _vehicleIconAsset(order.vehicleName),
                  progressBarState: status.progressBarState,
                  onTap: () => _openActiveOrder(order),
                ),
              );
            },
          ),
        ),
        if (_activeOrders.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _activeOrders.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _activeOrderIndex ? 18 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _activeOrderIndex
                        ? AppColors.primary500
                        : AppColors.gray200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  Future<void> _openTimeSheet() async {
    if (_scheduleLocked) return;
    final result = await TimeSheet.show(context);
    if (!mounted || result == null) return;

    if (result.isNow) {
      _cubit.setScheduledAt(null);
      setState(() {
        _pointsCardState = PointsCardState.defaultState;
        _scheduledDateLabel = null;
        _scheduledTimeLabel = null;
      });
    } else {
      final scheduledAt = result.scheduledAt!;
      _cubit.setScheduledAt(scheduledAt);
      setState(() {
        _pointsCardState = PointsCardState.later;
        _scheduledDateLabel = _formatDate(scheduledAt);
        _scheduledTimeLabel = _formatTime(scheduledAt);
      });
    }
    unawaited(_presentOrderTypeSheet());
  }

  Future<void> _openOrderTypeSheet() async {
    final result = await OrderTypeSheet.show(
      context,
      initialSelectedId: _cubit.state.isPriority ? 'priority' : 'normal',
    );
    if (!mounted || result == null) return;

    _cubit.setIsPriority(result.selectedOptionId == 'priority');
    context.pushNamed(RouteNames.moreDetails);
  }

  Future<void> _presentOrderTypeSheet() async {
    if (!mounted || _isOpeningOrderType) return;
    if (_cubit.state.selectedVehicleIndex == null) return;
    _isOpeningOrderType = true;
    try {
      await _openOrderTypeSheet();
    } finally {
      _isOpeningOrderType = false;
    }
  }

  Future<void> _onVehicleSelected(int index) async {
    await _cubit.selectVehicle(index);
    if (!mounted) return;
    await _presentOrderTypeSheet();
  }

  Future<void> _handleLogout({required bool logoutAll}) async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);
    _scaffoldKey.currentState?.closeDrawer();

    final result = logoutAll
        ? await _authRepository.logoutAll()
        : await _authRepository.logout();

    if (!mounted) return;
    setState(() => _isLoggingOut = false);

    result.fold(
      (failure) => AppSnackbar.showFailure(context, failure),
      (_) {
        getIt<ReferralCubit>().reset();
        getIt<NotificationsCubit>().reset();
        context.goNamed(RouteNames.login);
      },
    );
  }

  Future<void> _openProfile() async {
    _scaffoldKey.currentState?.closeDrawer();
    final result = await _customerProfileService.ensureProfileLoaded();
    if (!mounted) return;
    result.fold(
      (failure) => AppSnackbar.showFailure(context, failure),
      (_) => context.pushNamed(RouteNames.profile),
    );
  }

  Future<void> _onPointPressed(int index, String pointTitle) async {
    final isPickup = index == 0;
    final isDropoff = index == _midStops.length + 1;
    final stopType = isPickup
        ? 'pickup'
        : isDropoff
            ? 'dropoff'
            : 'intermediate';
    final midIndex = isPickup || isDropoff ? null : index - 1;

    final result = await context.pushNamed<SelectedLocationResult>(
      RouteNames.selectLocation,
      extra: SelectLocationArgs(
        searchHint: pointTitle,
        isOrderStop: true,
        stopType: stopType,
      ),
    );
    if (!mounted || result == null) return;
    _applyStop(
      stopType: stopType,
      midIndex: midIndex,
      result: result,
    );
  }

  Future<void> _onAddStopPressed() async {
    if (_midStops.length >= _maxMidStops) {
      AppSnackbar.show(
        context,
        text: 'يمكنك إضافة 5 نقاط توقف كحد أقصى',
        type: AppSnackbarType.warning,
      );
      return;
    }
    final result = await context.pushNamed<SelectedLocationResult>(
      RouteNames.selectLocation,
      extra: const SelectLocationArgs(
        searchHint: 'نقطة توقف متوسطة',
        isOrderStop: true,
        stopType: 'intermediate',
      ),
    );
    if (!mounted || result == null) return;
    _applyStop(stopType: 'intermediate', result: result);
  }

  void _applyStop({
    required String stopType,
    required SelectedLocationResult result,
    int? midIndex,
  }) {
    setState(() {
      if (stopType == 'pickup') {
        _pickup = result;
      } else if (stopType == 'dropoff') {
        _dropoff = result;
      } else if (midIndex != null && midIndex >= 0 && midIndex < _midStops.length) {
        _midStops[midIndex] = result;
      } else if (_midStops.length < _maxMidStops) {
        _midStops.add(result);
      }
    });
    _syncStopsToCubit();
    unawaited(_presentOrderTypeSheet());
  }

  void _onMidStopRemoved(int midIndex) {
    if (midIndex < 0 || midIndex >= _midStops.length) return;
    setState(() => _midStops.removeAt(midIndex));
    _syncStopsToCubit();
    unawaited(_presentOrderTypeSheet());
  }

  void _syncStopsToCubit() {
    final stops = <OrderStopModel>[
      if (_pickup != null) _pickup!.toStop('pickup'),
      for (final mid in _midStops) mid.toStop('intermediate'),
      if (_dropoff != null) _dropoff!.toStop('dropoff'),
    ];
    _cubit.setStops(
      stops,
      governorateId: _pickup?.governorateId ?? _dropoff?.governorateId,
    );
  }

  List<VehicleAdditionalService> _mapServices(
    List<VehicleServiceModel> services,
  ) {
    return services.map((s) {
      if (s.isPerUnit && s.maxQuantity != null && s.maxQuantity! > 1) {
        final options = <VehicleServiceRadioOption>[];
        for (var q = s.minQuantity ?? 1; q <= s.maxQuantity!; q++) {
          final price = s.amount * q;
          final label = q == 1 ? s.name : '${s.name} × $q';
          options.add(VehicleServiceRadioOption(
            id: '${s.id}_$q',
            label: label,
            priceLabel: '${_formatAmount(price)} ل.س',
          ));
        }
        return VehicleAdditionalService.expandableRadios(
          id: s.id.toString(),
          title: s.name,
          options: options,
        );
      }
      return VehicleAdditionalService.checkbox(
        id: s.id.toString(),
        title: s.name,
        trailingLabel: s.amountLabel,
      );
    }).toList();
  }

  static String _formatAmount(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaceOrderCubit, PlaceOrderState>(
      bloc: _cubit,
      builder: (context, cubitState) {
        final vehicles = cubitState.vehicleTypes;
        final selectedIdx = cubitState.selectedVehicleIndex;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: AppColors.gray100,
            drawer: Drawer(
              width: SideBar.width,
              backgroundColor: AppColors.gray100,
              elevation: 0,
              child: BlocBuilder<ReferralCubit, ReferralState>(
                bloc: getIt<ReferralCubit>(),
                builder: (context, referralState) {
                  return SideBar(
                    referralBadgeText: referralState.info?.drawerBadgeText,
                    onAccountTap: _openProfile,
                    onTabSelected: (index) {
                      _scaffoldKey.currentState?.closeDrawer();
                      switch (index) {
                        case 0:
                          context.pushNamed(RouteNames.myWallet);
                        case 1:
                          context.pushNamed(RouteNames.myOrders);
                        case 2:
                          context.pushNamed(RouteNames.myLocations);
                        case 3:
                          context.pushNamed(RouteNames.myFavoriteDrivers);
                        case 4:
                          context.pushNamed(RouteNames.myCoupons);
                        case 5:
                          context.pushNamed(RouteNames.referralCode);
                        case 6:
                          context.pushNamed(RouteNames.settings);
                      }
                    },
                    onLogoutFromThisDevice: () =>
                        _handleLogout(logoutAll: false),
                    onLogoutFromAllDevices: () =>
                        _handleLogout(logoutAll: true),
                  );
                },
              ),
            ),
            onDrawerChanged: (isOpened) {
              if (isOpened) {
                _customerProfileService.ensureProfileLoaded();
                unawaited(getIt<ReferralCubit>().ensureLoaded());
              }
            },
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(86),
              child: BlocBuilder<NotificationsCubit, NotificationsState>(
                bloc: getIt<NotificationsCubit>(),
                buildWhen: (previous, current) =>
                    previous.unreadCount != current.unreadCount,
                builder: (context, notificationsState) {
                  return AppBarHome(
                    unreadNotificationsCount: notificationsState.unreadCount,
                    onMenuPressed: () =>
                        _scaffoldKey.currentState?.openDrawer(),
                    onNotificationPressed: () async {
                      await context.pushNamed(RouteNames.notifications);
                      if (!mounted) return;
                      unawaited(
                        getIt<NotificationsCubit>().refreshUnreadCount(),
                      );
                    },
                  );
                },
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildActiveOrdersSection(),
                    PointsCard(
                      state: _pointsCardState,
                      locationsLocked: _locationsLocked,
                      scheduleLocked: _scheduleLocked,
                      scheduledDateLabel: _scheduledDateLabel,
                      scheduledTimeLabel: _scheduledTimeLabel,
                      midStopCount: _midStops.length,
                      pickupLabel: _pickup?.displayTitle,
                      dropoffLabel: _dropoff?.displayTitle,
                      midStopLabels: [
                        for (final stop in _midStops) stop.displayTitle,
                      ],
                      onAddStopPressed: _locationsLocked ||
                              _midStops.length >= _maxMidStops
                          ? null
                          : _onAddStopPressed,
                      onRefuelPressed:
                          _scheduleLocked ? null : _openTimeSheet,
                      onPointPressed:
                          _locationsLocked ? null : _onPointPressed,
                      onMidStopRemoved:
                          _locationsLocked ? null : _onMidStopRemoved,
                    ),
                    const SizedBox(height: 30),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'المركبات المتاحة',
                          style: AppTextStyles.arabicBold22.copyWith(
                            color: AppColors.gray950,
                          ),
                        ),
                        const Spacer(),
                        AppButton(
                          text: 'كيف بقرر؟',
                          type: AppButtonType.secondary,
                          size: AppButtonSize.medium,
                          borderRadius: 8,
                          horizontalPadding: 10,
                          buttonHeight: 35,
                          textStyle: AppTextStyles.arabicBold16,
                          onPressed: () =>
                              context.pushNamed(RouteNames.vehiclesGuide),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (cubitState.isLoadingVehicles && vehicles.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      for (var index = 0;
                          index < vehicles.length;
                          index++) ...[
                        if (index > 0) const SizedBox(height: 12),
                        VehicleCard(
                          title: vehicles[index].name,
                          iconAsset: _vehicleIconAsset(vehicles[index].name),
                          description:
                              vehicles[index].description ?? '',
                          volumeLabel: vehicles[index].dimensionsLabel.isEmpty
                              ? 'الحجم'
                              : vehicles[index].dimensionsLabel,
                          weightLabel: vehicles[index].weightLabel.isEmpty
                              ? 'الوزن'
                              : vehicles[index].weightLabel,
                          state: selectedIdx == index
                              ? VehicleCardState.selected
                              : VehicleCardState.defaultState,
                          onTap: () => _onVehicleSelected(index),
                        ),
                        if (selectedIdx == index &&
                            cubitState.vehicleServices.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          AdditionalServicesSection(
                            key: ValueKey('services_$index'),
                            services: _mapServices(
                              cubitState.vehicleServices,
                            ),
                            onServiceToggled: (serviceId, quantity) {
                              final id = int.tryParse(
                                serviceId.split('_').first,
                              );
                              if (id == null) return;
                              _cubit.toggleService(id, quantity: quantity);
                              unawaited(_presentOrderTypeSheet());
                            },
                          ),
                        ],
                      ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Maps vehicle name to a local SVG asset for the icon fallback.
  static String _vehicleIconAsset(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('موتور') || lower.contains('دراجة')) {
      return AppAssets.vehicleMotorcycleIcon;
    }
    if (lower.contains('سيارة')) return AppAssets.vehicleCarIcon;
    if (lower.contains('بيك')) return AppAssets.vehicleSmallTruckIcon;
    if (lower.contains('فان')) return AppAssets.vehicleSchoolBusIcon;
    if (lower.contains('براد')) return AppAssets.vehicleBigTruckIcon;
    return AppAssets.vehicleSchoolBusIcon;
  }
}
