import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/order_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum MyOrderCardType { defaultType, priority, forHome }

enum OrderStatusTag { completed, scheduled, ongoing, cancelled }

class MyOrderCard extends StatelessWidget {
  const MyOrderCard({
    super.key,
    required this.type,
    required this.pickupTitle,
    required this.pickupSubtitle,
    required this.deliveryTitle,
    required this.deliverySubtitle,
    required this.priceLabel,
    required this.vehicleLabel,
    this.vehicleIconAsset = AppAssets.vehicleSchoolBusIcon,
    this.statusTag,
    this.orderTitle,
    this.orderId,
    this.dateLabel,
    this.timeLabel,
    this.midStopsCount,
    this.progressBarState = OrderProgressBarState.waiting,
    this.onTap,
  });

  final MyOrderCardType type;
  final OrderStatusTag? statusTag;
  final String? orderTitle;
  final String? orderId;
  final String? dateLabel;
  final String? timeLabel;
  final String pickupTitle;
  final String pickupSubtitle;
  final String deliveryTitle;
  final String deliverySubtitle;
  final int? midStopsCount;
  final String priceLabel;
  final String vehicleLabel;
  final String vehicleIconAsset;
  final OrderProgressBarState progressBarState;
  final VoidCallback? onTap;

  bool get _isPriority => type == MyOrderCardType.priority;
  bool get _isForHome => type == MyOrderCardType.forHome;

  Color get _borderColor =>
      _isPriority ? AppColors.accent500 : AppColors.gray200;

  String get _resolvedTitle {
    if (orderTitle != null) return orderTitle!;
    return _isPriority ? 'طلب أولوية' : 'طلب عادي';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderColor, width: 1),
          ),
          child: _isForHome ? _buildForHome() : _buildDefaultOrPriority(),
        ),
      ),
    );
  }

  Widget _buildDefaultOrPriority() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _resolvedTitle,
                    style: AppTextStyles.arabicBold14.copyWith(
                      color: _isPriority
                          ? AppColors.accent500
                          : AppColors.gray700,
                    ),
                  ),
                  if (orderId != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'ID:$orderId',
                      style: AppTextStyles.arabicRegular9.copyWith(
                        color: AppColors.gray400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (statusTag != null) _OrderStatusChip(tag: statusTag!),
          ],
        ),
        if (dateLabel != null || timeLabel != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              if (dateLabel != null) ...[
                SvgPicture.asset(
                  AppAssets.timeSheetCalendarIcon,
                  width: 12,
                  height: 12,
                  colorFilter: const ColorFilter.mode(
                    AppColors.gray400,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  dateLabel!,
                  style: AppTextStyles.arabicRegular10.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ],
              if (dateLabel != null && timeLabel != null)
                const SizedBox(width: 12),
              if (timeLabel != null) ...[
                SvgPicture.asset(
                  AppAssets.timeSheetClockIcon,
                  width: 12,
                  height: 12,
                  colorFilter: const ColorFilter.mode(
                    AppColors.gray400,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  timeLabel!,
                  style: AppTextStyles.arabicRegular10.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 20),
        _LocationsRow(
          pickupTitle: pickupTitle,
          pickupSubtitle: pickupSubtitle,
          deliveryTitle: deliveryTitle,
          deliverySubtitle: deliverySubtitle,
          midStopsCount: midStopsCount,
        ),
        const SizedBox(height: 16),
        _PriceVehicleRow(
          priceLabel: priceLabel,
          vehicleLabel: vehicleLabel,
          vehicleIconAsset: vehicleIconAsset,
        ),
      ],
    );
  }

  Widget _buildForHome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LocationsRow(
          pickupTitle: pickupTitle,
          pickupSubtitle: pickupSubtitle,
          deliveryTitle: deliveryTitle,
          deliverySubtitle: deliverySubtitle,
          midStopsCount: midStopsCount,
        ),
        const SizedBox(height: 16),
        OrderProgressBar(state: progressBarState, atomSize: 36),
        const SizedBox(height: 16),
        _PriceVehicleRow(
          priceLabel: priceLabel,
          vehicleLabel: vehicleLabel,
          vehicleIconAsset: vehicleIconAsset,
        ),
      ],
    );
  }
}

class _OrderStatusChip extends StatelessWidget {
  const _OrderStatusChip({required this.tag});

  final OrderStatusTag tag;

  String get _label => switch (tag) {
    OrderStatusTag.completed => 'مكتمل',
    OrderStatusTag.scheduled => 'مجدولة',
    OrderStatusTag.ongoing => 'جارية',
    OrderStatusTag.cancelled => 'ملغاة',
  };

  Color get _foreground => switch (tag) {
    OrderStatusTag.completed => AppColors.success500,
    OrderStatusTag.scheduled => AppColors.gray400,
    OrderStatusTag.ongoing => AppColors.accent500,
    OrderStatusTag.cancelled => AppColors.error500,
  };

  Color get _background => switch (tag) {
    OrderStatusTag.completed => AppColors.success50,
    OrderStatusTag.scheduled => AppColors.gray100,
    OrderStatusTag.ongoing => AppColors.accent100,
    OrderStatusTag.cancelled => AppColors.error100,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _label,
        style: AppTextStyles.arabicBold10.copyWith(color: _foreground),
      ),
    );
  }
}

class _LocationsRow extends StatelessWidget {
  const _LocationsRow({
    required this.pickupTitle,
    required this.pickupSubtitle,
    required this.deliveryTitle,
    required this.deliverySubtitle,
    this.midStopsCount,
  });

  final String pickupTitle;
  final String pickupSubtitle;
  final String deliveryTitle;
  final String deliverySubtitle;
  final int? midStopsCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _LocationPoint(
            iconAsset: AppAssets.orderStatusPickupIcon,
            title: pickupTitle,
            subtitle: pickupSubtitle,
          ),
        ),
        if (midStopsCount != null && midStopsCount! > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Column(
              children: [
                Text(
                  '$midStopsCount نقاط توقف',
                  style: AppTextStyles.arabicBold8.copyWith(
                    color: AppColors.accent500,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 56,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      8,
                      (index) => Container(
                        width: 4,
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: AppColors.primary500,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _LocationPoint(
            iconAsset: AppAssets.orderStatusDeliveryIcon,
            title: deliveryTitle,
            subtitle: deliverySubtitle,
          ),
        ),
      ],
    );
  }
}

class _LocationPoint extends StatelessWidget {
  const _LocationPoint({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
  });

  final String iconAsset;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    // RTL: icon is first → sits on the right of title/subtitle.
    // Top padding keeps the title slightly above the icon.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: SvgPicture.asset(iconAsset, width: 20, height: 20),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.arabicRegular8.copyWith(
                  color: AppColors.gray400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriceVehicleRow extends StatelessWidget {
  const _PriceVehicleRow({
    required this.priceLabel,
    required this.vehicleLabel,
    required this.vehicleIconAsset,
  });

  final String priceLabel;
  final String vehicleLabel;
  final String vehicleIconAsset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(vehicleIconAsset, width: 24, height: 24),
        Text(
          vehicleLabel,
          style: AppTextStyles.arabicBold14.copyWith(color: AppColors.gray950),
        ),
        const Spacer(),
        Text(
          priceLabel,
          style: AppTextStyles.arabicBold14.copyWith(
            color: AppColors.primary500,
          ),
        ),
      ],
    );
  }
}
