import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/view_models/place_order/place_order_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ReviewOrderView extends StatelessWidget {
  const ReviewOrderView({super.key});

  PlaceOrderCubit get _cubit => getIt<PlaceOrderCubit>();

  String _paymentMethodLabel(String method) => switch (method) {
    'wallet' => 'المحفظة',
    'cash' => 'الدفع النقدي',
    'mtn' => 'كاش MTN',
    'credit_card' => 'الدفع الالكتروني',
    _ => method,
  };

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return BlocConsumer<PlaceOrderCubit, PlaceOrderState>(
      bloc: _cubit,
      listenWhen: (prev, curr) =>
          prev.createdOrder != curr.createdOrder ||
          prev.errorMessage != curr.errorMessage,
      listener: (context, state) {
        if (state.createdOrder != null) {
          context.pushNamed(RouteNames.receivedOrder);
        }
        if (state.errorMessage != null) {
          AppSnackbar.show(
            context,
            text: state.errorMessage!,
            type: AppSnackbarType.error,
          );
          _cubit.clearError();
        }
      },
      builder: (context, state) {
        final stops = state.stops;
        final vehicle = state.selectedVehicle;
        final estimate = state.activeEstimate;
        final coupon = state.coupon;

        final orderInfo = <(String, String)>[
          if (state.scheduledAt != null)
            ('وقت التعبئة', _formatDateTime(state.scheduledAt!))
          else
            ('وقت التعبئة', 'تعبئة الآن'),
          ('نوع المركبة', vehicle?.name ?? ''),
          if (vehicle != null && vehicle.dimensionsLabel.isNotEmpty)
            ('الحجم المتاح', vehicle.dimensionsLabel),
          if (vehicle != null && vehicle.weightLabel.isNotEmpty)
            ('الوزن المتاح', vehicle.weightLabel),
          if (state.selectedServiceQuantities.isNotEmpty)
            (
              'خدمات إضافية',
              '${state.selectedServiceQuantities.length} خدمة إضافية',
            ),
          ('عدد الحزم', '${state.packageCount} حزمة'),
          ('نوع الطلب', state.isPriority ? 'أولوية' : 'عادي'),
        ];

        final paymentRows = <(String, String)>[];
        if (estimate != null) {
          for (final item in estimate.items) {
            paymentRows.add((item.label, item.amountLabel));
          }
        }
        if (coupon != null) {
          paymentRows.add(('خصم الكوبون', '-${coupon.discountLabel}'));
        }

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.gray100,
            appBar: AppBarTitleBack(
              title: 'مراجعة الطلب',
              backgroundColor: AppColors.white,
              onBackPressed: () => context.pop(),
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    children: [
                      _ReviewSectionCard(
                        title: 'نقاط الشحن و التوقف',
                        iconAsset: AppAssets.mapPointIcon,
                        child: Column(
                          children: [
                            for (var i = 0; i < stops.length; i++)
                              _StopRow(
                                title:
                                    stops[i].formattedAddress ??
                                    stops[i].stopType,
                                subtitle:
                                    [
                                          stops[i].contactName,
                                          stops[i].contactPhone,
                                          stops[i].additionalDetails,
                                        ]
                                        .where((s) => s != null && s.isNotEmpty)
                                        .join(' - '),
                                iconAsset: stops[i].isPickup
                                    ? AppAssets.pointsPickUpIcon
                                    : stops[i].isDropoff
                                    ? AppAssets.pointsDropOffIcon
                                    : AppAssets.pointsMidStopIcon,
                                showConnectorAbove: i > 0,
                                showConnectorBelow: i < stops.length - 1,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ReviewSectionCard(
                        title: 'معلومات الطلب',
                        iconAsset: AppAssets.customTileDocumentIcon,
                        child: Column(
                          children: [
                            for (var i = 0; i < orderInfo.length; i++) ...[
                              if (i > 0) const SizedBox(height: 10),
                              _InfoRow(
                                label: orderInfo[i].$1,
                                value: orderInfo[i].$2,
                                labelColor: AppColors.gray400,
                                valueColor: AppColors.gray950,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ReviewSectionCard(
                        title: 'تفاصيل الدفع و التكلفة',
                        iconAsset: AppAssets.deliveryItemDollarIcon,
                        child: Column(
                          children: [
                            for (var i = 0; i < paymentRows.length; i++) ...[
                              if (i > 0) const SizedBox(height: 10),
                              _InfoRow(
                                label: paymentRows[i].$1,
                                value: paymentRows[i].$2,
                                valueColor: AppColors.accent500,
                              ),
                            ],
                            const SizedBox(height: 24),
                            _InfoRow(
                              label: 'المبلغ الكلي',
                              value: state.orderTotalLabel,
                              valueColor: AppColors.accent500,
                              isBoldValue: true,
                            ),
                            const SizedBox(height: 10),
                            _InfoRow(
                              label: 'طريقة الدفع',
                              value: _paymentMethodLabel(state.paymentMethod),
                              valueColor: AppColors.accent500,
                              isBoldValue: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: AppColors.white,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
                    child: AppButton(
                      text: !state.hasEnoughWalletBalance
                          ? 'شحن المحفظة و التأكيد'
                          : 'تأكيد الطلب',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      state: state.isSubmitting
                          ? AppButtonState.disabled
                          : null,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isSubmitting
                          ? null
                          : () async {
                              if (!state.hasEnoughWalletBalance) {
                                await context.pushNamed(RouteNames.myWallet);
                                if (!context.mounted) return;
                                await _cubit.loadWalletBalance();
                                return;
                              }
                              await _cubit.placeOrder();
                            },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'AM' : 'PM';
    return '$day/$month/${dt.year} - ${hour12.toString().padLeft(2, '0')}:$minute $period';
  }
}

class _ReviewSectionCard extends StatelessWidget {
  const _ReviewSectionCard({
    required this.title,
    required this.iconAsset,
    required this.child,
  });

  final String title;
  final String iconAsset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvgPicture.asset(iconAsset, width: 16, height: 16),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicBold12.copyWith(
                    color: AppColors.primary800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.showConnectorAbove,
    required this.showConnectorBelow,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final bool showConnectorAbove;
  final bool showConnectorBelow;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          child: Column(
            children: [
              if (showConnectorAbove)
                const _DashedConnector(height: 4)
              else
                const SizedBox(height: 4),
              SvgPicture.asset(iconAsset, width: 20, height: 20),
              if (showConnectorBelow)
                const _DashedConnector(height: 28)
              else
                const SizedBox(height: 4),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular12.copyWith(
                    color: AppColors.primary950,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicRegular9.copyWith(
                      color: AppColors.gray400,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.labelColor = AppColors.primary950,
    this.isBoldValue = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color labelColor;
  final bool isBoldValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicRegular12.copyWith(color: labelColor),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style:
              (isBoldValue
                      ? AppTextStyles.arabicBold12
                      : AppTextStyles.arabicRegular12)
                  .copyWith(color: valueColor),
        ),
      ],
    );
  }
}

class _DashedConnector extends StatelessWidget {
  const _DashedConnector({this.height = 24});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: height,
      child: const CustomPaint(painter: _DashedLinePainter()),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary500
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashHeight = 3.0;
    const gap = 2.0;
    var y = 0.0;

    while (y < size.height) {
      final endY = (y + dashHeight).clamp(0.0, size.height);
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, endY),
        paint,
      );
      y += dashHeight + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
