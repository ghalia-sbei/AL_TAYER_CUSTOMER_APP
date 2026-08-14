import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_radio_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum PaymentOptionTileState { defaultState, selected }

class PaymentOptionTile extends StatelessWidget {
  const PaymentOptionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    this.iconSize = 32,
    this.circularIcon = false,
    this.state = PaymentOptionTileState.defaultState,
    this.enabled = true,
    this.badgeLabel,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final double iconSize;
  final bool circularIcon;
  final PaymentOptionTileState state;
  final bool enabled;
  final String? badgeLabel;
  final VoidCallback? onTap;

  bool get _isSelected => state == PaymentOptionTileState.selected;
  bool get _hasBadge => badgeLabel != null && badgeLabel!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final icon = Opacity(
      opacity: enabled ? 1 : 0.45,
      child: SvgPicture.asset(
        iconAsset,
        width: iconSize,
        height: iconSize,
        fit: BoxFit.cover,
      ),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isSelected ? AppColors.primary500 : AppColors.gray200,
                width: _isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                if (circularIcon)
                  ClipOval(
                    child: SizedBox(
                      width: iconSize,
                      height: iconSize,
                      child: icon,
                    ),
                  )
                else
                  icon,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              textAlign: TextAlign.right,
                              style: AppTextStyles.arabicBold16.copyWith(
                                color: enabled
                                    ? AppColors.gray950
                                    : AppColors.gray400,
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
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.arabicRegular12.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                    ],
                  ),
                ),
                AppRadioButton<bool>(
                  value: true,
                  groupValue: _isSelected,
                  onChanged: !enabled || onTap == null
                      ? null
                      : (_) => onTap!(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
