import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/points_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/view_models/order_detail/order_detail_cubit.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/cancellation_info_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/main_order_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/my_order_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/order_details_bottom_bar.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/payment_info_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OrderDetailsView extends StatefulWidget {
  const OrderDetailsView({super.key});

  @override
  State<OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<OrderDetailsView> {
  @override
  void initState() {
    super.initState();
    context.read<OrderDetailCubit>().load();
  }

  OrderStatusTag _mapStatusTag(String status) => switch (status) {
        'completed' => OrderStatusTag.completed,
        'cancelled' => OrderStatusTag.cancelled,
        'driver_en_route_to_pickup' || 'out_for_delivery' =>
          OrderStatusTag.ongoing,
        _ => OrderStatusTag.scheduled,
      };

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderDetailCubit, OrderDetailState>(
      listenWhen: (prev, curr) =>
          prev.errorMessage != curr.errorMessage ||
          prev.successMessage != curr.successMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnackbar.show(
            context,
            text: state.errorMessage!,
            type: AppSnackbarType.error,
          );
          context.read<OrderDetailCubit>().clearError();
        }
        if (state.successMessage != null) {
          AppSnackbar.show(
            context,
            text: state.successMessage!,
            type: AppSnackbarType.success,
          );
          context.read<OrderDetailCubit>().clearSuccess();
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.order == null) {
          return Scaffold(
            backgroundColor: AppColors.gray100,
            appBar: AppBarTitleBack(
              title: 'تفاصيل الطلب',
              onBackPressed: () => context.pop(),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final order = state.order;
        if (order == null) {
          return Scaffold(
            backgroundColor: AppColors.gray100,
            appBar: AppBarTitleBack(
              title: 'تفاصيل الطلب',
              onBackPressed: () => context.pop(),
            ),
            body: const Center(child: Text('لم يتم العثور على الطلب')),
          );
        }

        final statusTag = _mapStatusTag(order.status);
        final isCancelled = statusTag == OrderStatusTag.cancelled;
        final isCompleted = statusTag == OrderStatusTag.completed;
        final showSnackbar = !isCompleted && !isCancelled;

        final stops = order.stops
            .map((s) => PointsCardStop(
                  title: s.formattedAddress ?? '',
                  subtitle:
                      [s.contactName, s.contactPhone]
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' - '),
                  iconAsset: s.isPickup
                      ? AppAssets.pointsPickUpIcon
                      : s.isDropoff
                          ? AppAssets.pointsDropOffIcon
                          : AppAssets.pointsMidStopIcon,
                ))
            .toList();

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.gray100,
            appBar: AppBarTitleIconBack(
              title: 'تفاصيل الطلب',
              leadingAssetPath: AppBarIcons.cancel,
              leadingColorize: false,
              onLeadingPressed: () => context.pop(),
              onBackPressed: () => context.pop(),
            ),
            body: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  if (showSnackbar) ...[
                    const AppSnackbar(
                      text:
                          'النظام عم يعالج طلبك هلق، فيك تضغط على "تتبع الطلب" لتشوف كل الخطوات الجاية مباشرة.',
                      type: AppSnackbarType.defaultType,
                      showDismiss: false,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (isCancelled) ...[
                    const SizedBox(height: 12),
                    const CancellationInfoCard(),
                    const SizedBox(height: 16),
                  ],
                  MainOrderCard(
                    type: order.isPriority
                        ? MainOrderCardType.priority
                        : MainOrderCardType.defaultType,
                    statusTag: statusTag,
                    orderId: order.orderNumber,
                    dateLabel: _extractDate(order.createdAt),
                    timeLabel: _extractTime(order.createdAt),
                    stops: stops,
                  ),
                  const SizedBox(height: 20),
                  if (order.financial != null) ...[
                    Text(
                      'معلومات الدفع',
                      style: AppTextStyles.arabicBold22.copyWith(
                        color: AppColors.gray950,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PaymentInfoCard(
                      state: isCompleted
                          ? PaymentInfoCardState.invoice
                          : PaymentInfoCardState.wallet,
                    ),
                  ],
                ],
              ),
            ),
            bottomNavigationBar: OrderDetailsBottomBar(
              variant: isCancelled
                  ? OrderDetailsBottomBarVariant.cancelled
                  : isCompleted
                      ? OrderDetailsBottomBarVariant.completed
                      : OrderDetailsBottomBarVariant.active,
              onPrimaryPressed: () {},
              onSecondaryPressed: () {},
            ),
          ),
        );
      },
    );
  }

  String _extractDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final parts = raw.split(' ');
    if (parts.isEmpty) return raw;
    final dateParts = parts.first.split('-');
    if (dateParts.length == 3) {
      return '${dateParts[2]}/${dateParts[1]}/${dateParts[0]}';
    }
    return parts.first;
  }

  String _extractTime(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final parts = raw.split(' ');
    if (parts.length >= 2) return parts.sublist(1).join(' ');
    return '';
  }
}
