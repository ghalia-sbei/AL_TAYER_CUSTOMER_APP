import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum CustomTileTrailing { arrow, toggle }

class CustomTile extends StatelessWidget {
  const CustomTile({
    super.key,
    required this.title,
    required this.iconAsset,
    this.subtitle,
    this.secondarySubtitle,
    this.badgeLabel,
    this.trailing = CustomTileTrailing.arrow,
    this.toggleState = AppToggleState.inactive,
    this.onToggleChanged,
    this.onTap,
  });

  final String title;
  final String iconAsset;
  final String? subtitle;
  final String? secondarySubtitle;
  final String? badgeLabel;
  final CustomTileTrailing trailing;
  final AppToggleState toggleState;
  final ValueChanged<bool>? onToggleChanged;
  final VoidCallback? onTap;

  static const double _radius = 16;
  static const double _iconSize = 20;
  static const double _arrowSize = 20;

  bool get _hasSubtitle => subtitle != null && subtitle!.trim().isNotEmpty;
  bool get _hasSecondarySubtitle =>
      secondarySubtitle != null && secondarySubtitle!.trim().isNotEmpty;
  bool get _hasBadge => badgeLabel != null && badgeLabel!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          onTap: trailing == CustomTileTrailing.toggle ? null : onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            iconAsset,
                            width: _iconSize,
                            height: _iconSize,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              title,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.arabicBold16.copyWith(
                                color: AppColors.primary800,
                              ),
                            ),
                          ),
                          if (_hasBadge) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warning50,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                badgeLabel!,
                                style: AppTextStyles.arabicBold10.copyWith(
                                  color: AppColors.warning500,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (_hasSubtitle) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.arabicRegular12.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      ],
                      if (_hasSecondarySubtitle) ...[
                        const SizedBox(height: 2),
                        Text(
                          secondarySubtitle!,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.arabicRegular12.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (trailing == CustomTileTrailing.toggle)
                  AppToggle(state: toggleState, onChanged: onToggleChanged)
                else
                  SvgPicture.asset(
                    AppAssets.locationCardReplyIcon,
                    width: _arrowSize,
                    height: _arrowSize,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
