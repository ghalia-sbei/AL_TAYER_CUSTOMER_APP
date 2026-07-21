import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TabSidebar extends StatelessWidget {
  const TabSidebar({
    super.key,
    required this.title,
    required this.iconAsset,
    this.isSelected = false,
    this.badgeText,
    this.isDestructive = false,
    this.onTap,
  });

  final String title;
  final String iconAsset;
  final bool isSelected;
  final String? badgeText;
  final bool isDestructive;
  final VoidCallback? onTap;

  static const double _radius = 6;
  static const double _height = 50;

  Color get _foregroundColor =>
      isDestructive ? AppColors.error500 : AppColors.gray950;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: _height,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary500
                    : AppColors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  iconAsset,
                  width: 24,
                  height: 24,
                  colorFilter: isDestructive
                      ? const ColorFilter.mode(
                          AppColors.error500,
                          BlendMode.srcIn,
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: badgeText != null
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  title,
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.arabicBold14.copyWith(
                                    color: _foregroundColor,
                                    height: 1,
                                    leadingDistribution:
                                        TextLeadingDistribution.even,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent500,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  badgeText!,
                                  style: AppTextStyles.arabicBold10.copyWith(
                                    color: AppColors.white,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Text(
                            title,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.arabicBold14.copyWith(
                              color: _foregroundColor,
                              height: 1,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
