import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Trailing control on the left of [ProfileSettingsCard].
///
/// Design states: `default` → [arrow], `with toggle` → [withToggle],
/// `add` → [add], `warning` → [warning].
enum ProfileSettingsCardTrailing { arrow, withToggle, add, warning }

class ProfileSettingsCard extends StatelessWidget {
  const ProfileSettingsCard({
    super.key,
    required this.title,
    this.subtitle,
    this.showSubtitle = false,
    this.hasIcon = true,
    this.iconAsset,
    this.trailing = ProfileSettingsCardTrailing.arrow,
    this.toggleState = AppToggleState.inactive,
    this.onToggleChanged,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool showSubtitle;
  final bool hasIcon;
  final String? iconAsset;
  final ProfileSettingsCardTrailing trailing;
  final AppToggleState toggleState;
  final ValueChanged<bool>? onToggleChanged;
  final VoidCallback? onTap;

  static const double _radius = 12;
  static const double _iconSize = 32;
  static const double _trailingIconSize = 24;

  @override
  Widget build(BuildContext context) {
    final isWarning = trailing == ProfileSettingsCardTrailing.warning;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: isWarning ? AppColors.warning50 : AppColors.white,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          onTap:
              trailing == ProfileSettingsCardTrailing.withToggle ? null : onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              border: isWarning
                  ? Border.all(color: AppColors.warning500, width: 1)
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (hasIcon) ...[
                  SvgPicture.asset(
                    iconAsset ?? AppAssets.profilePersonalInfoIcon,
                    width: _iconSize,
                    height: _iconSize,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.arabicBold14.copyWith(
                          color: AppColors.gray950,
                        ),
                      ),
                      if (showSubtitle &&
                          subtitle != null &&
                          subtitle!.isNotEmpty) ...[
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
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildTrailing(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrailing() {
    switch (trailing) {
      case ProfileSettingsCardTrailing.arrow:
        return const SpecialArrowIcon(
          color: AppColors.primary500,
          size: 14,
        );
      case ProfileSettingsCardTrailing.withToggle:
        return AppToggle(
          state: toggleState,
          onChanged: onToggleChanged,
        );
      case ProfileSettingsCardTrailing.add:
        return SvgPicture.asset(
          AppAssets.profileSettingsAddIcon,
          width: _trailingIconSize,
          height: _trailingIconSize,
        );
      case ProfileSettingsCardTrailing.warning:
        return SvgPicture.asset(
          AppAssets.profileSettingsWarningIcon,
          width: _trailingIconSize,
          height: _trailingIconSize,
        );
    }
  }
}
