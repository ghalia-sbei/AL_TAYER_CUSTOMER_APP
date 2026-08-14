import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/views/support_center_view.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/add_tip_dialog.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/cancel_order_dialogs.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/tracking_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TrackingOrderView extends StatefulWidget {
  const TrackingOrderView({super.key, this.args = const TrackingOrderArgs()});

  final TrackingOrderArgs args;

  @override
  State<TrackingOrderView> createState() => _TrackingOrderViewState();
}

class _TrackingOrderViewState extends State<TrackingOrderView> {
  static const _damascus = LatLng(33.5138, 36.2765);

  late TrackingSheetMode _mode;
  late TrackingOrderStatus _status;
  late CanceledReason _canceledReason;
  late PendingPickupPhase _pendingPickupPhase;
  String? _mapSnackbarMessage;

  @override
  void initState() {
    super.initState();
    _mode = widget.args.initialMode;
    _status = widget.args.status;
    _canceledReason = widget.args.canceledReason;
    _pendingPickupPhase = widget.args.pendingPickupPhase;
    _mapSnackbarMessage = widget.args.mapSnackbarMessage;
  }

  void _toggleMode() {
    setState(() {
      _mode = _mode == TrackingSheetMode.uncollapsed
          ? TrackingSheetMode.collapsed
          : TrackingSheetMode.uncollapsed;
    });
  }

  void _openSupportCenter() {
    context.pushNamed(
      RouteNames.supportCenter,
      extra: const SupportCenterArgs(
        lockTicketType: SupportTicketType.issue,
        orderContextMessage: 'يوجد مشكلة في الطلب #21fwy27',
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final showSupport =
        _status.showSupportInAppBar &&
        !(_status == TrackingOrderStatus.pendingPickup &&
            _pendingPickupPhase == PendingPickupPhase.loading);

    if (showSupport) {
      return AppBarTitleIconBack(
        title: _status.appBarTitle,
        leadingAssetPath: AppBarIcons.support,
        leadingColorize: false,
        backgroundColor: AppColors.gray50,
        onLeadingPressed: _openSupportCenter,
        onBackPressed: () => context.pop(),
      );
    }

    return AppBarTitleBack(
      title: _status.appBarTitle,
      backgroundColor: AppColors.gray50,
      onBackPressed: () => context.pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        resizeToAvoidBottomInset: false,
        appBar: _buildAppBar(),
        body: Stack(
          fit: StackFit.expand,
          children: [
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: _damascus,
                zoom: 14,
              ),
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              markers: {
                const Marker(
                  markerId: MarkerId('tracking_point'),
                  position: _damascus,
                ),
              },
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_mapSnackbarMessage != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: AppSnackbar(
                        text: _mapSnackbarMessage!,
                        type: AppSnackbarType.defaultType,
                        onDismiss: () =>
                            setState(() => _mapSnackbarMessage = null),
                      ),
                    ),
                  TrackingBottomSheet(
                    status: _status,
                    mode: _mode,
                    canceledReason: _canceledReason,
                    pendingPickupPhase: _pendingPickupPhase,
                    onToggleMode: _toggleMode,
                    onEditOrder: () => context.pushNamed(RouteNames.editOrder),
                    onAddTip: () => AddTipDialog.show(context),
                    onRetry: () {
                      setState(
                        () => _status = TrackingOrderStatus.searchingForDriver,
                      );
                    },
                    onCancelOrder: () => CancelOrderDialogs.show(
                      context,
                      offerUpgrade:
                          _status == TrackingOrderStatus.searchingForDriver ||
                          _status == TrackingOrderStatus.noDriverFound,
                      onCanceled: () {
                        setState(() {
                          _status = TrackingOrderStatus.canceled;
                          _canceledReason = CanceledReason.userCanceled;
                          _mapSnackbarMessage = null;
                        });
                      },
                    ),
                    onNeedHelp: _openSupportCenter,
                    onCallDriver: () {
                      // Wired when call-driver flow is ready.
                    },
                    onBookmarkDriver: () {
                      // Wired when bookmark-driver flow is ready.
                    },
                    onRateDriver: () =>
                        context.pushNamed(RouteNames.rateDriver),
                    onReorder: () {
                      // Wired when reorder flow is ready.
                    },
                    onOrderDetails: () =>
                        context.pushNamed(RouteNames.orderDetails),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
