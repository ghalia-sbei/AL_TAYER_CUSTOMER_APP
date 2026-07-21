import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum PointsCardState { defaultState, later, midpoint }

class PointsCard extends StatelessWidget {
  const PointsCard({
    super.key,
    this.state = PointsCardState.defaultState,
    this.scheduledDateLabel,
    this.scheduledTimeLabel,
    this.onRefuelPressed,
    this.onAddStopPressed,
  });

  final PointsCardState state;
  final String? scheduledDateLabel;
  final String? scheduledTimeLabel;
  final VoidCallback? onRefuelPressed;
  final VoidCallback? onAddStopPressed;

  static const double _radius = 12;
  static const double _iconSize = 20;
  static const double _connectorHeight = 24;

  @override
  Widget build(BuildContext context) {
    final points = <_PointItem>[
      const _PointItem(
        title: 'نقطة التعبئة',
        iconAsset: AppAssets.pointsPickUpIcon,
      ),
      if (state == PointsCardState.midpoint)
        const _PointItem(
          title: 'نقطة توقف متوسطة',
          iconAsset: AppAssets.pointsMidStopIcon,
        ),
      const _PointItem(
        title: 'نقطة التوقف الأخيرة',
        iconAsset: AppAssets.pointsDropOffIcon,
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.gray50,
          borderRadius: BorderRadius.circular(_radius),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    for (var index = 0; index < points.length; index++) ...[
                      SvgPicture.asset(
                        points[index].iconAsset,
                        width: _iconSize,
                        height: _iconSize,
                      ),
                      if (index < points.length - 1)
                        const _DashedVerticalLine(height: _connectorHeight),
                    ],
                  ],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < points.length; index++) ...[
                        SizedBox(
                          height: _iconSize,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              points[index].title,
                              textAlign: TextAlign.right,
                              style: AppTextStyles.arabicBold10.copyWith(
                                color: AppColors.gray400,
                              ),
                            ),
                          ),
                        ),
                        if (index < points.length - 1)
                          const SizedBox(height: _connectorHeight),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _AddStopButton(onPressed: onAddStopPressed),
                _RefuelSection(
                  state: state,
                  scheduledDateLabel: scheduledDateLabel,
                  scheduledTimeLabel: scheduledTimeLabel,
                  onPressed: onRefuelPressed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PointItem {
  const _PointItem({required this.title, required this.iconAsset});

  final String title;
  final String iconAsset;
}

class _DashedVerticalLine extends StatelessWidget {
  const _DashedVerticalLine({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: height,
      child: CustomPaint(
        painter: _DashedLinePainter(color: AppColors.primary500),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashHeight = 4.0;
    const gap = 3.0;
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
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _AddStopButton extends StatelessWidget {
  const _AddStopButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '+',
              style: AppTextStyles.arabicBold14.copyWith(
                color: AppColors.primary600,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              'إضافة نقطة توقف',
              style: AppTextStyles.arabicBold14.copyWith(
                color: AppColors.primary600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefuelSection extends StatelessWidget {
  const _RefuelSection({
    required this.state,
    this.scheduledDateLabel,
    this.scheduledTimeLabel,
    this.onPressed,
  });

  final PointsCardState state;
  final String? scheduledDateLabel;
  final String? scheduledTimeLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = state == PointsCardState.later
        ? 'تعبئة لاحقاً'
        : 'تعبئة الآن';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton(
          text: label,
          type: AppButtonType.primary,
          size: AppButtonSize.small,
          backgroundColor: AppColors.accent100,
          pressedBackgroundColor: AppColors.accent200,
          foregroundColor: AppColors.accent500,
          textStyle: AppTextStyles.arabicBold14,
          onPressed: onPressed,
          showIcon: true,
          iconPosition: AppButtonIconPosition.left,
          icon: const SpecialArrowIcon(color: AppColors.accent500, size: 12),
        ),
        if (state == PointsCardState.later) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                AppAssets.pointsDateIcon,
                width: 12,
                height: 12,
                colorFilter: const ColorFilter.mode(
                  AppColors.accent500,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  scheduledDateLabel ?? '12/07/2026',
                  style: AppTextStyles.arabicRegular10.copyWith(
                    color: AppColors.accent500,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SvgPicture.asset(
                AppAssets.pointsTimeIcon,
                width: 12,
                height: 12,
                colorFilter: const ColorFilter.mode(
                  AppColors.accent500,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  scheduledTimeLabel ?? '02:00 PM',
                  style: AppTextStyles.arabicRegular10.copyWith(
                    color: AppColors.accent500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
