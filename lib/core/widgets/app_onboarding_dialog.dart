import 'package:flutter/material.dart';

import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_step_bar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';

class AppOnboardingDialog extends StatelessWidget {
  const AppOnboardingDialog({
    super.key,
    required this.currentIndex,
    required this.length,
    required this.title,
    required this.description,
    required this.primaryButtonText,
    required this.onPrimaryPressed,
    this.showBackButton = false,
    this.onBackPressed,
    this.backButtonText = 'تراجع',
  });

  static const double _buttonHeight = 36;
  static const double _buttonPadding = 12;
  static const double _buttonRadius = 8;

  final int currentIndex;
  final int length;

  final String title;
  final String description;

  final String primaryButtonText;
  final VoidCallback onPrimaryPressed;

  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final String backButtonText;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 50),
          AppStepBar(currentIndex: currentIndex, length: length),
          const SizedBox(height: 20),
          AppTitleSubtitle(
            title: title,
            subtitle: description,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              if (showBackButton) ...[
                AppButton(
                  text: backButtonText,
                  type: AppButtonType.tertiary,
                  size: AppButtonSize.medium,
                  buttonHeight: _buttonHeight,
                  horizontalPadding: _buttonPadding,
                  borderRadius: _buttonRadius,
                  textStyle: AppTextStyles.arabicBold16,
                  showIcon: true,
                  iconPosition: AppButtonIconPosition.right,
                  icon: const SpecialArrowIcon(color: AppColors.primary500),
                  onPressed: onBackPressed,
                ),
                const SizedBox(width: 20),
              ],
              Expanded(
                child: AppButton(
                  text: primaryButtonText,
                  type: AppButtonType.primary,
                  size: AppButtonSize.large,
                  buttonHeight: _buttonHeight,
                  horizontalPadding: _buttonPadding,
                  borderRadius: _buttonRadius,
                  isExpanded: true,
                  onPressed: onPrimaryPressed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
