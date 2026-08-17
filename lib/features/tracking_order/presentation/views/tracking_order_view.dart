import 'dart:async';
import 'dart:ui' as ui;

import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/home/presentation/models/home_args.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/views/support_center_view.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/edit_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/rate_driver_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/tracking_order/tracking_order_cubit.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/add_tip_dialog.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/cancel_order_dialogs.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/tracking_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class TrackingOrderView extends StatefulWidget {
  const TrackingOrderView({super.key, this.args = const TrackingOrderArgs()});

  final TrackingOrderArgs args;

  @override
  State<TrackingOrderView> createState() => _TrackingOrderViewState();
}

class _TrackingOrderViewState extends State<TrackingOrderView> {
  static const _fallbackCenter = LatLng(33.5138, 36.2765);
  static const _stopIconLogicalSize = 40.0;
  static const _driverIconLogicalSize = 48.0;

  late TrackingSheetMode _mode;
  late final TrackingOrderCubit _cubit;
  GoogleMapController? _mapController;

  BitmapDescriptor? _pickupIcon;
  BitmapDescriptor? _dropoffIcon;
  BitmapDescriptor? _midStopIcon;
  BitmapDescriptor? _driverIcon;
  int? _fittedOrderId;

  @override
  void initState() {
    super.initState();
    _mode = widget.args.initialMode;
    _cubit = getIt<TrackingOrderCubit>(param1: widget.args);
    _cubit.start();
    unawaited(_loadMapIcons());
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _cubit.close();
    super.dispose();
  }

  Future<BitmapDescriptor> _bitmapFromSvg(
    String assetPath, {
    required double logicalSize,
  }) async {
    final pictureInfo = await vg.loadPicture(SvgAssetLoader(assetPath), null);
    try {
      final dpr =
          ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 3.0;
      final width = (logicalSize * dpr).round();
      final height = (logicalSize * dpr).round();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final src = pictureInfo.size;
      final scale = width / (src.width == 0 ? 1 : src.width);
      canvas.scale(scale);
      canvas.drawPicture(pictureInfo.picture);
      final image = await recorder.endRecording().toImage(width, height);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      return BitmapDescriptor.bytes(
        byteData!.buffer.asUint8List(),
        imagePixelRatio: dpr,
      );
    } finally {
      pictureInfo.picture.dispose();
    }
  }

  Future<void> _loadMapIcons() async {
    final results = await Future.wait([
      _bitmapFromSvg(
        AppAssets.orderStatusPickupIcon,
        logicalSize: _stopIconLogicalSize,
      ),
      _bitmapFromSvg(
        AppAssets.orderStatusDeliveryIcon,
        logicalSize: _stopIconLogicalSize,
      ),
      _bitmapFromSvg(
        AppAssets.orderStatusWaitingIcon,
        logicalSize: _stopIconLogicalSize,
      ),
      _bitmapFromSvg(
        AppAssets.vehicleMotorcycleIcon,
        logicalSize: _driverIconLogicalSize,
      ),
    ]);
    if (!mounted) return;
    setState(() {
      _pickupIcon = results[0];
      _dropoffIcon = results[1];
      _midStopIcon = results[2];
      _driverIcon = results[3];
    });
  }

  List<OrderStopResponseModel> _orderedStops(OrderModel order) {
    final pickup = order.stops.where((s) => s.isPickup);
    final mids = order.stops.where((s) => !s.isPickup && !s.isDropoff);
    final dropoff = order.stops.where((s) => s.isDropoff);
    return [...pickup, ...mids, ...dropoff];
  }

  List<LatLng> _stopLatLngs(OrderModel? order) {
    if (order == null) return const [];
    final points = <LatLng>[];
    for (final stop in _orderedStops(order)) {
      final lat = stop.latitude;
      final lng = stop.longitude;
      if (lat == null || lng == null) continue;
      points.add(LatLng(lat, lng));
    }
    return points;
  }

  Set<Marker> _markers(TrackingOrderState state) {
    final markers = <Marker>{};
    final order = state.order;

    if (order != null) {
      for (final stop in _orderedStops(order)) {
        final lat = stop.latitude;
        final lng = stop.longitude;
        if (lat == null || lng == null) continue;

        final BitmapDescriptor icon;
        if (stop.isPickup) {
          icon = _pickupIcon ?? BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueAzure,
              );
        } else if (stop.isDropoff) {
          icon = _dropoffIcon ?? BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueOrange,
              );
        } else {
          icon = _midStopIcon ?? BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueViolet,
              );
        }

        markers.add(
          Marker(
            markerId: MarkerId('stop_${stop.id}_${stop.stopType}'),
            position: LatLng(lat, lng),
            icon: icon,
            anchor: const Offset(0.5, 0.5),
            zIndexInt: 1,
          ),
        );
      }
    }

    final driver = state.driverLatLng;
    if (driver != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver_location'),
          position: driver,
          icon: _driverIcon ?? BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueGreen,
              ),
          anchor: const Offset(0.5, 0.5),
          zIndexInt: 2,
        ),
      );
    }

    if (markers.isEmpty) {
      markers.add(
        const Marker(
          markerId: MarkerId('tracking_point'),
          position: _fallbackCenter,
        ),
      );
    }

    return markers;
  }

  Future<void> _fitToStopsAndDriver(TrackingOrderState state) async {
    final controller = _mapController;
    if (controller == null) return;

    final points = <LatLng>[
      ..._stopLatLngs(state.order),
      if (state.driverLatLng != null) state.driverLatLng!,
    ];
    if (points.isEmpty) return;

    if (points.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, 14),
      );
      return;
    }

    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (final point in points.skip(1)) {
      minLat = minLat < point.latitude ? minLat : point.latitude;
      maxLat = maxLat > point.latitude ? maxLat : point.latitude;
      minLng = minLng < point.longitude ? minLng : point.longitude;
      maxLng = maxLng > point.longitude ? maxLng : point.longitude;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        72,
      ),
    );
  }

  void _maybeFitCamera(TrackingOrderState state) {
    final orderId = state.order?.id;
    if (orderId == null || _mapController == null) return;
    if (_fittedOrderId == orderId) return;
    _fittedOrderId = orderId;
    unawaited(_fitToStopsAndDriver(state));
  }

  void _toggleMode() {
    setState(() {
      _mode = _mode == TrackingSheetMode.uncollapsed
          ? TrackingSheetMode.collapsed
          : TrackingSheetMode.uncollapsed;
    });
  }

  void _openSupportCenter() {
    final orderNumber = _cubit.state.order?.orderNumber;
    context.pushNamed(
      RouteNames.supportCenter,
      extra: SupportCenterArgs(
        lockTicketType: SupportTicketType.issue,
        orderContextMessage: orderNumber != null && orderNumber.isNotEmpty
            ? 'يوجد مشكلة في الطلب #$orderNumber'
            : 'يوجد مشكلة في الطلب',
      ),
    );
  }

  void _goHome() {
    context.goNamed(
      RouteNames.home,
      extra: const HomeArgs(showActiveOrder: true),
    );
  }

  PreferredSizeWidget _buildAppBar(TrackingOrderState state) {
    final showSupport = state.status.showSupportInAppBar &&
        !(state.status == TrackingOrderStatus.driverEnRouteToPickup &&
            state.pendingPickupPhase == PendingPickupPhase.loading);

    if (showSupport) {
      return AppBarTitleIconBack(
        title: state.status.appBarTitle,
        leadingAssetPath: AppBarIcons.support,
        leadingColorize: false,
        backgroundColor: AppColors.gray50,
        onLeadingPressed: _openSupportCenter,
        onBackPressed: _goHome,
      );
    }

    return AppBarTitleBack(
      title: state.status.appBarTitle,
      backgroundColor: AppColors.gray50,
      onBackPressed: _goHome,
    );
  }

  Future<void> _submitTip(int amount) async {
    final orderId = _cubit.state.orderId;
    if (orderId == null) {
      AppSnackbar.show(
        context,
        text: 'تعذر إضافة الإكرامية. رقم الطلب غير متوفر.',
        type: AppSnackbarType.error,
      );
      return;
    }

    final result = await getIt<OrdersRepository>().addTip(
      orderId,
      amount: amount,
    );
    if (!mounted) return;
    result.fold(
      (failure) => AppSnackbar.show(
        context,
        text: failure.message,
        type: AppSnackbarType.error,
      ),
      (message) => AppSnackbar.show(
        context,
        text: message,
        type: AppSnackbarType.success,
      ),
    );
  }

  void _openTipDialog() {
    final total = _cubit.state.order?.financial?.finalPrice.round() ??
        AddTipDialog.orderBaseTotal;
    AddTipDialog.show(
      context,
      orderTotal: total,
      onConfirmed: (amount) => _submitTip(amount),
    );
  }

  Future<void> _onCallDriver() async {
    final phone = (_cubit.state.driverPhone ?? '').trim();
    if (phone.isEmpty) {
      AppSnackbar.show(
        context,
        text: 'رقم السائق غير متوفر حالياً.',
        type: AppSnackbarType.error,
      );
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'اتصال بالسائق',
              style: AppTextStyles.arabicBold18.copyWith(
                color: AppColors.primary800,
              ),
            ),
            content: Text(
              phone,
              textAlign: TextAlign.center,
              style: AppTextStyles.arabicBold20.copyWith(
                color: AppColors.primary500,
                letterSpacing: 0.5,
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  'إغلاق',
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  final uri = Uri(scheme: 'tel', path: phone);
                  try {
                    await launchUrl(uri);
                  } catch (_) {
                    if (!mounted) return;
                    AppSnackbar.show(
                      context,
                      text: 'تعذر فتح تطبيق الاتصال.',
                      type: AppSnackbarType.error,
                    );
                  }
                },
                child: Text(
                  'اتصال',
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<TrackingOrderCubit, TrackingOrderState>(
        listenWhen: (prev, curr) =>
            prev.driverLatLng != curr.driverLatLng ||
            prev.order?.id != curr.order?.id ||
            prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppSnackbar.show(
              context,
              text: state.errorMessage!,
              type: AppSnackbarType.error,
            );
          }
          _maybeFitCamera(state);
          final driver = state.driverLatLng;
          final map = _mapController;
          if (driver != null &&
              map != null &&
              state.status.tracksDriverLocation &&
              _fittedOrderId != null) {
            unawaited(map.animateCamera(CameraUpdate.newLatLng(driver)));
          }
        },
        builder: (context, state) {
          final stopPoints = _stopLatLngs(state.order);
          final cameraTarget = state.driverLatLng ??
              (stopPoints.isNotEmpty ? stopPoints.first : _fallbackCenter);

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              _goHome();
            },
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                backgroundColor: AppColors.gray100,
                resizeToAvoidBottomInset: false,
                appBar: _buildAppBar(state),
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: cameraTarget,
                        zoom: 14,
                      ),
                      onMapCreated: (controller) {
                        _mapController = controller;
                        _maybeFitCamera(state);
                      },
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      mapToolbarEnabled: false,
                      compassEnabled: false,
                      markers: _markers(state),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (state.mapSnackbarMessage != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: AppSnackbar(
                                text: state.mapSnackbarMessage!,
                                type: AppSnackbarType.defaultType,
                                onDismiss: _cubit.clearMapSnackbar,
                              ),
                            ),
                          TrackingBottomSheet(
                            status: state.status,
                            mode: _mode,
                            canceledReason: state.canceledReason,
                            pendingPickupPhase: state.pendingPickupPhase,
                            driverName: state.driverName,
                            driverAvatarUrl: state.driverAvatarUrl,
                            driverVehicleLabel: state.driverVehicleLabel,
                            driverRating: state.driverRating,
                            onToggleMode: _toggleMode,
                            onEditOrder: () {
                              final orderId = state.orderId;
                              if (orderId == null) return;
                              context.pushNamed(
                                RouteNames.editOrder,
                                extra: EditOrderArgs(orderId: orderId),
                              );
                            },
                            onAddTip: _openTipDialog,
                            onTipSelected: (amount) => _submitTip(amount),
                            onCustomTipPressed: _openTipDialog,
                            onRetry: () => _cubit.setStatus(
                              TrackingOrderStatus.searchingForDriver,
                            ),
                            onCancelOrder: () => CancelOrderDialogs.show(
                              context,
                              orderId: state.orderId,
                              orderTotal:
                                  state.order?.financial?.finalPrice.round(),
                              offerUpgrade: state.status ==
                                      TrackingOrderStatus.searchingForDriver ||
                                  state.status ==
                                      TrackingOrderStatus.noDriverFound,
                              onCanceled: (reasonId) async {
                                final orderId = state.orderId;
                                if (orderId != null) {
                                  final result = await getIt<OrdersRepository>()
                                      .cancelOrder(
                                    orderId,
                                    cancellationReasonId: reasonId,
                                  );
                                  if (!mounted) return;
                                  result.fold(
                                    (failure) => AppSnackbar.show(
                                      context,
                                      text: failure.message,
                                      type: AppSnackbarType.error,
                                    ),
                                    (_) => _cubit.setCanceled(),
                                  );
                                  return;
                                }
                                _cubit.setCanceled();
                              },
                            ),
                            onNeedHelp: _openSupportCenter,
                            onCallDriver: _onCallDriver,
                            onBookmarkDriver: () {
                              // Wired when bookmark-driver flow is ready.
                            },
                            onRateDriver: () {
                              final driverId = state.driverId;
                              if (driverId == null) {
                                AppSnackbar.show(
                                  context,
                                  text:
                                      'تعذر فتح التقييم حالياً. بيانات السائق غير متوفرة.',
                                  type: AppSnackbarType.error,
                                );
                                return;
                              }
                              context.pushNamed(
                                RouteNames.rateDriver,
                                extra: RateDriverArgs(
                                  driverId: driverId,
                                  driverName: state.driverName,
                                  driverAvatarUrl: state.driverAvatarUrl,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
