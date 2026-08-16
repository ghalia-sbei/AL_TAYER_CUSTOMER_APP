import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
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
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TrackingOrderView extends StatefulWidget {
  const TrackingOrderView({super.key, this.args = const TrackingOrderArgs()});

  final TrackingOrderArgs args;

  @override
  State<TrackingOrderView> createState() => _TrackingOrderViewState();
}

class _TrackingOrderViewState extends State<TrackingOrderView> {
  static const _fallbackCenter = LatLng(33.5138, 36.2765);

  late TrackingSheetMode _mode;
  late final TrackingOrderCubit _cubit;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _mode = widget.args.initialMode;
    _cubit = getIt<TrackingOrderCubit>(param1: widget.args);
    _cubit.start();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _cubit.close();
    super.dispose();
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
        onBackPressed: () => context.pop(),
      );
    }

    return AppBarTitleBack(
      title: state.status.appBarTitle,
      backgroundColor: AppColors.gray50,
      onBackPressed: () => context.pop(),
    );
  }

  Set<Marker> _markers(TrackingOrderState state) {
    final driver = state.driverLatLng;
    if (driver != null && state.status.tracksDriverLocation) {
      return {
        Marker(
          markerId: const MarkerId('driver_location'),
          position: driver,
        ),
      };
    }

    final pickup = state.order?.stops.where((s) => s.isPickup).firstOrNull;
    if (pickup?.latitude != null && pickup?.longitude != null) {
      return {
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(pickup!.latitude!, pickup.longitude!),
        ),
      };
    }

    return {
      const Marker(
        markerId: MarkerId('tracking_point'),
        position: _fallbackCenter,
      ),
    };
  }

  Future<void> _maybeMoveCamera(LatLng? target) async {
    if (target == null || _mapController == null) return;
    await _mapController!.animateCamera(CameraUpdate.newLatLng(target));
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

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<TrackingOrderCubit, TrackingOrderState>(
        listenWhen: (prev, curr) =>
            prev.driverLatLng != curr.driverLatLng ||
            prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppSnackbar.show(
              context,
              text: state.errorMessage!,
              type: AppSnackbarType.error,
            );
          }
          _maybeMoveCamera(state.driverLatLng);
        },
        builder: (context, state) {
          final cameraTarget = state.driverLatLng ??
              () {
                final pickup =
                    state.order?.stops.where((s) => s.isPickup).firstOrNull;
                if (pickup?.latitude != null && pickup?.longitude != null) {
                  return LatLng(pickup!.latitude!, pickup.longitude!);
                }
                return _fallbackCenter;
              }();

          return Directionality(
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
                    onMapCreated: (controller) => _mapController = controller,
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
                                final result =
                                    await getIt<OrdersRepository>().cancelOrder(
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
                          onCallDriver: () {
                            // Wired when call-driver flow is ready.
                          },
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
          );
        },
      ),
    );
  }
}
