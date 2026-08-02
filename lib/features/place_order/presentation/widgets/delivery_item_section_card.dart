import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DeliveryItemSectionCard extends StatelessWidget {
  const DeliveryItemSectionCard({
    super.key,
    required this.title,
    required this.iconAsset,
    this.isExpandable = true,
    this.isExpanded = true,
    this.onExpandedChanged,
    this.trailing,
    this.child,
  });

  final String title;
  final String iconAsset;
  final bool isExpandable;
  final bool isExpanded;
  final ValueChanged<bool>? onExpandedChanged;
  final Widget? trailing;
  final Widget? child;

  static const double _radius = 12;
  static const double _iconSize = 16;

  void _toggle() {
    if (!isExpandable || onExpandedChanged == null) return;
    onExpandedChanged!(!isExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final showBody = !isExpandable || isExpanded;

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(_radius),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: isExpandable ? _toggle : null,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  SvgPicture.asset(
                    iconAsset,
                    width: _iconSize,
                    height: _iconSize,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.arabicBold12.copyWith(
                        color: AppColors.primary800,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                  if (isExpandable) ...[
                    const SizedBox(width: 8),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.gray400,
                    ),
                  ],
                ],
              ),
            ),
            if (showBody && child != null) ...[
              const SizedBox(height: 12),
              child!,
            ],
          ],
        ),
      ),
    );
  }
}
