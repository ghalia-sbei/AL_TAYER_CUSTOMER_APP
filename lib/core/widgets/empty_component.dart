import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class EmptyComponent extends StatelessWidget {
  const EmptyComponent({
    super.key,
    required this.iconAsset,
    required this.text,
    required this.text2,
    this.button = false,
    this.buttonText = 'إرسال',
    this.onButtonPressed,
    this.iconWidth = 160,
    this.iconHeight = 160,
    this.isButtonExpanded = true,
    this.buttonIcon,
    this.showButtonIcon = false,
    this.buttonIconPosition = AppButtonIconPosition.left,
  });

  final String iconAsset;
  final String text;
  final String text2;
  final bool button;
  final String buttonText;
  final VoidCallback? onButtonPressed;
  final double iconWidth;
  final double iconHeight;
  final bool isButtonExpanded;
  final Widget? buttonIcon;
  final bool showButtonIcon;
  final AppButtonIconPosition buttonIconPosition;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: iconWidth,
              height: iconHeight,
              fit: BoxFit.contain,
            ),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.arabicBold24.copyWith(
                color: AppColors.gray950,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              text2,
              textAlign: TextAlign.center,
              style: AppTextStyles.arabicRegular16.copyWith(
                color: AppColors.gray400,
                height: 1.5,
              ),
            ),
            if (button) ...[
              const SizedBox(height: 24),
              AppButton(
                text: buttonText,
                type: AppButtonType.primary,
                size: AppButtonSize.medium,
                isExpanded: isButtonExpanded,
                showIcon: showButtonIcon,
                icon: buttonIcon,
                iconPosition: buttonIconPosition,
                borderRadius: 8,
                textStyle: AppTextStyles.arabicBold16,
                onPressed: onButtonPressed,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
