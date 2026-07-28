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
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final double iconSize;
  final bool circularIcon;
  final PaymentOptionTileState state;
  final VoidCallback? onTap;

  bool get _isSelected => state == PaymentOptionTileState.selected;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(
      iconAsset,
      width: iconSize,
      height: iconSize,
      fit: BoxFit.cover,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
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
                      Text(
                        title,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.arabicBold16.copyWith(
                          color: AppColors.gray950,
                        ),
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
                  onChanged: onTap == null ? null : (_) => onTap!(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
