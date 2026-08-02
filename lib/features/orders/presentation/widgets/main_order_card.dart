import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/points_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/my_order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum MainOrderCardType { defaultType, priority }

class MainOrderCard extends StatelessWidget {
  const MainOrderCard({
    super.key,
    this.type = MainOrderCardType.defaultType,
    this.statusTag = OrderStatusTag.scheduled,
    this.orderTitle,
    this.orderId,
    this.dateLabel,
    this.timeLabel,
    required this.stops,
  });

  final MainOrderCardType type;
  final OrderStatusTag statusTag;
  final String? orderTitle;
  final String? orderId;
  final String? dateLabel;
  final String? timeLabel;
  final List<PointsCardStop> stops;

  bool get _isPriority => type == MainOrderCardType.priority;

  Color get _borderColor =>
      _isPriority ? AppColors.accent500 : AppColors.gray200;

  String get _resolvedTitle {
    if (orderTitle != null) return orderTitle!;
    return _isPriority ? 'طلب أولوية' : 'طلب عادي';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.gray50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor),
        ),
        child: Column(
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
                _StatusChip(tag: statusTag),
              ],
            ),
            if (dateLabel != null || timeLabel != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (dateLabel != null) ...[
                    SvgPicture.asset(
                      AppAssets.pointsDateIcon,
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
                      AppAssets.pointsTimeIcon,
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
            PointsCard(state: PointsCardState.viewOnly, stops: stops),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.tag});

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
