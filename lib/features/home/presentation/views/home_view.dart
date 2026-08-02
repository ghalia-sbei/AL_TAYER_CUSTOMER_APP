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
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/my_order_card.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/order_progress_bar.dart';
import 'package:flutter/material.dart';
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
  final PageController _ongoingOrdersController = PageController();
  int? _selectedVehicleIndex;
  bool _isLoggingOut = false;
  PointsCardState _pointsCardState = PointsCardState.midpoint;
  String? _scheduledDateLabel;
  String? _scheduledTimeLabel;
  late bool _showActiveOrder;
  var _ongoingOrderIndex = 0;

  static const _ongoingOrders = [
    _OngoingHomeOrder(
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 3,
      priceLabel: '50,000 ل.س',
      vehicleLabel: 'فان',
      progressBarState: OrderProgressBarState.waiting,
    ),
    _OngoingHomeOrder(
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 2,
      priceLabel: '35,000 ل.س',
      vehicleLabel: 'موتور',
      vehicleIconAsset: AppAssets.vehicleMotorcycleIcon,
      progressBarState: OrderProgressBarState.searchingForDriver,
    ),
    _OngoingHomeOrder(
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 1,
      priceLabel: '80,000 ل.س',
      vehicleLabel: 'فان',
      progressBarState: OrderProgressBarState.pendingDelivery,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _showActiveOrder = widget.args.showActiveOrder;
  }

  @override
  void didUpdateWidget(covariant HomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.args.showActiveOrder != widget.args.showActiveOrder) {
      _showActiveOrder = widget.args.showActiveOrder;
    }
  }

  @override
  void dispose() {
    _ongoingOrdersController.dispose();
    super.dispose();
  }

  static const _vehicles = [
    _VehicleItem(
      title: 'موتور',
      iconAsset: AppAssets.vehicleMotorcycleIcon,
      description: 'مثالي للخضراوات، الأكل، الأغراض الصغيرة و الوثائق.',
      volumeLabel: '0.3*0.3*0.3 متر',
      weightLabel: 'حد أقصى 10 كغ',
      additionalServices: [
        VehicleAdditionalService.checkbox(
          id: 'thermal_bag',
          title: 'حقيبة حرارية',
          trailingLabel: 'مجاناً',
        ),
      ],
    ),
    _VehicleItem(title: 'سيارة', iconAsset: AppAssets.vehicleCarIcon),
    _VehicleItem(title: 'بيك أب', iconAsset: AppAssets.vehicleSmallTruckIcon),
    _VehicleItem(title: 'فان', iconAsset: AppAssets.vehicleSchoolBusIcon),
    _VehicleItem(
      title: 'براد صغير',
      iconAsset: AppAssets.vehicleBigTruckIcon,
      description:
          'مثالية لتوصيل الأغراض الصغيرة، سرير مفرد، أريكة تتسع لشخصين، طاولة طعام صغيرة.',
      volumeLabel: '2.8*1.5*1.5 متر',
      weightLabel: 'حد أقصى 1000 كغ',
      additionalServices: [
        VehicleAdditionalService.expandableRadios(
          id: 'door_to_door',
          title: 'تحميل و تفريغ من الباب للباب',
          options: [
            VehicleServiceRadioOption(
              id: 'driver_only',
              label: 'السائق فقط',
              priceLabel: '50 ل.س',
            ),
            VehicleServiceRadioOption(
              id: 'driver_one_helper',
              label: 'السائق + مساعد واحد',
              priceLabel: '120 ل.س',
            ),
            VehicleServiceRadioOption(
              id: 'driver_two_helpers',
              label: 'السائق + مساعدين اثنين',
              priceLabel: '180 ل.س',
            ),
          ],
        ),
      ],
    ),
  ];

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
    final result = await TimeSheet.show(context);
    if (!mounted || result == null) {
      return;
    }

    setState(() {
      if (result.isNow) {
        _pointsCardState = PointsCardState.defaultState;
        _scheduledDateLabel = null;
        _scheduledTimeLabel = null;
      } else {
        final scheduledAt = result.scheduledAt!;
        _pointsCardState = PointsCardState.later;
        _scheduledDateLabel = _formatDate(scheduledAt);
        _scheduledTimeLabel = _formatTime(scheduledAt);
      }
    });
  }

  Future<void> _openOrderTypeSheet() async {
    final result = await OrderTypeSheet.show(context);
    if (!mounted || result == null) return;
    context.pushNamed(RouteNames.moreDetails);
  }

  Future<void> _handleLogout({required bool logoutAll}) async {
    if (_isLoggingOut) {
      return;
    }

    setState(() => _isLoggingOut = true);
    _scaffoldKey.currentState?.closeDrawer();

    final result = logoutAll
        ? await _authRepository.logoutAll()
        : await _authRepository.logout();

    if (!mounted) {
      return;
    }

    setState(() => _isLoggingOut = false);

    result.fold(
      (failure) => AppSnackbar.showFailure(context, failure),
      (_) => context.goNamed(RouteNames.login),
    );
  }

  Future<void> _openProfile() async {
    _scaffoldKey.currentState?.closeDrawer();
    final result = await _customerProfileService.ensureProfileLoaded();
    if (!mounted) {
      return;
    }

    result.fold(
      (failure) => AppSnackbar.showFailure(context, failure),
      (_) => context.pushNamed(RouteNames.profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.gray100,
        drawer: Drawer(
          width: SideBar.width,
          backgroundColor: AppColors.gray100,
          elevation: 0,
          child: SideBar(
            onAccountTap: _openProfile,
            onTabSelected: (index) {
              if (index == 0) {
                _scaffoldKey.currentState?.closeDrawer();
                context.pushNamed(RouteNames.myWallet);
                return;
              }
              if (index == 1) {
                _scaffoldKey.currentState?.closeDrawer();
                context.pushNamed(RouteNames.myOrders);
                return;
              }
              if (index == 2) {
                _scaffoldKey.currentState?.closeDrawer();
                context.pushNamed(RouteNames.myLocations);
                return;
              }
              if (index == 3) {
                _scaffoldKey.currentState?.closeDrawer();
                context.pushNamed(RouteNames.myFavoriteDrivers);
                return;
              }
              if (index == 4) {
                _scaffoldKey.currentState?.closeDrawer();
                context.pushNamed(RouteNames.myCoupons);
                return;
              }
              if (index == 5) {
                _scaffoldKey.currentState?.closeDrawer();
                context.pushNamed(RouteNames.referralCode);
                return;
              }
              if (index == 6) {
                _scaffoldKey.currentState?.closeDrawer();
                context.pushNamed(RouteNames.settings);
              }
            },
            onLogoutFromThisDevice: () => _handleLogout(logoutAll: false),
            onLogoutFromAllDevices: () => _handleLogout(logoutAll: true),
          ),
        ),
        onDrawerChanged: (isOpened) {
          if (isOpened) {
            _customerProfileService.ensureProfileLoaded();
          }
        },
        appBar: AppBarHome(
          onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
          onNotificationPressed: () =>
              context.pushNamed(RouteNames.notifications),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_showActiveOrder) ...[
                  Text(
                    'جارية الآن',
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 186,
                    child: PageView.builder(
                      controller: _ongoingOrdersController,
                      itemCount: _ongoingOrders.length,
                      onPageChanged: (index) {
                        setState(() => _ongoingOrderIndex = index);
                      },
                      itemBuilder: (context, index) {
                        final order = _ongoingOrders[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: MyOrderCard(
                            type: MyOrderCardType.forHome,
                            pickupTitle: order.pickupTitle,
                            pickupSubtitle: order.pickupSubtitle,
                            deliveryTitle: order.deliveryTitle,
                            deliverySubtitle: order.deliverySubtitle,
                            midStopsCount: order.midStopsCount,
                            priceLabel: order.priceLabel,
                            vehicleLabel: order.vehicleLabel,
                            vehicleIconAsset: order.vehicleIconAsset,
                            progressBarState: order.progressBarState,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  _OngoingOrdersIndicator(
                    count: _ongoingOrders.length,
                    activeIndex: _ongoingOrderIndex,
                  ),
                  const SizedBox(height: 24),
                ],
                PointsCard(
                  state: _pointsCardState,
                  scheduledDateLabel: _scheduledDateLabel,
                  scheduledTimeLabel: _scheduledTimeLabel,
                  onAddStopPressed: () {},
                  onRefuelPressed: _openTimeSheet,
                  onPointPressed: (pointTitle) {
                    context.pushNamed(
                      RouteNames.selectLocation,
                      extra: SelectLocationArgs(searchHint: pointTitle),
                    );
                  },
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
                for (var index = 0; index < _vehicles.length; index++) ...[
                  if (index > 0) const SizedBox(height: 12),
                  VehicleCard(
                    title: _vehicles[index].title,
                    iconAsset: _vehicles[index].iconAsset,
                    description: _vehicles[index].description,
                    volumeLabel: _vehicles[index].volumeLabel,
                    weightLabel: _vehicles[index].weightLabel,
                    state: _selectedVehicleIndex == index
                        ? VehicleCardState.selected
                        : VehicleCardState.defaultState,
                    onTap: () {
                      setState(() => _selectedVehicleIndex = index);
                      _openOrderTypeSheet();
                    },
                  ),
                  if (_selectedVehicleIndex == index &&
                      _vehicles[index].additionalServices.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    AdditionalServicesSection(
                      key: ValueKey('services_$index'),
                      services: _vehicles[index].additionalServices,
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
  }
}

class _OngoingHomeOrder {
  const _OngoingHomeOrder({
    required this.pickupTitle,
    required this.pickupSubtitle,
    required this.deliveryTitle,
    required this.deliverySubtitle,
    required this.priceLabel,
    required this.vehicleLabel,
    required this.progressBarState,
    this.midStopsCount,
    this.vehicleIconAsset = AppAssets.vehicleSchoolBusIcon,
  });

  final String pickupTitle;
  final String pickupSubtitle;
  final String deliveryTitle;
  final String deliverySubtitle;
  final int? midStopsCount;
  final String priceLabel;
  final String vehicleLabel;
  final String vehicleIconAsset;
  final OrderProgressBarState progressBarState;
}

class _OngoingOrdersIndicator extends StatelessWidget {
  const _OngoingOrdersIndicator({
    required this.count,
    required this.activeIndex,
  });

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: i == activeIndex ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == activeIndex
                  ? AppColors.primary500
                  : AppColors.gray200,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ],
    );
  }
}

class _VehicleItem {
  const _VehicleItem({
    required this.title,
    required this.iconAsset,
    this.description = 'الوصف',
    this.volumeLabel = 'الحجم',
    this.weightLabel = 'الوزن',
    this.additionalServices = const [],
  });

  final String title;
  final String iconAsset;
  final String description;
  final String volumeLabel;
  final String weightLabel;
  final List<VehicleAdditionalService> additionalServices;
}
