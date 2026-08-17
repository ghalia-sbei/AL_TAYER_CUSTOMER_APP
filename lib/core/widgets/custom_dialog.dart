import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:flutter/material.dart';

class CustomDialog extends StatelessWidget {
  const CustomDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.content,
    required this.primaryButtonText,
    required this.secondaryButtonText,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.secondaryButtonType = AppButtonType.secondary,
    this.secondaryBackgroundColor,
    this.secondaryForegroundColor,
    this.secondaryBorderColor,
    this.textAlign = TextAlign.right,
    this.contentSpacing = 8,
    this.closeOnPrimary = true,
    this.closeOnSecondary = true,
  });

  final String title;
  final String? subtitle;
  final Widget? content;
  final String primaryButtonText;
  final String secondaryButtonText;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;
  final AppButtonType secondaryButtonType;
  final Color? secondaryBackgroundColor;
  final Color? secondaryForegroundColor;
  final Color? secondaryBorderColor;
  final TextAlign textAlign;
  final double contentSpacing;
  final bool closeOnPrimary;
  final bool closeOnSecondary;

  static const double _buttonHeight = 36;
  static const double _buttonRadius = 8;
  static const double _buttonHorizontalPadding = 12;

  static Future<void> show({
    required BuildContext context,
    required String title,
    String? subtitle,
    Widget? content,
    required String primaryButtonText,
    required String secondaryButtonText,
    VoidCallback? onPrimaryPressed,
    VoidCallback? onSecondaryPressed,
    AppButtonType secondaryButtonType = AppButtonType.secondary,
    Color? secondaryBackgroundColor,
    Color? secondaryForegroundColor,
    Color? secondaryBorderColor,
    TextAlign textAlign = TextAlign.right,
    double contentSpacing = 8,
    bool barrierDismissible = true,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => CustomDialog(
        title: title,
        subtitle: subtitle,
        content: content,
        primaryButtonText: primaryButtonText,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onPrimaryPressed,
        onSecondaryPressed: onSecondaryPressed,
        secondaryButtonType: secondaryButtonType,
        secondaryBackgroundColor: secondaryBackgroundColor,
        secondaryForegroundColor: secondaryForegroundColor,
        secondaryBorderColor: secondaryBorderColor,
        textAlign: textAlign,
        contentSpacing: contentSpacing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (subtitle != null)
                AppTitleSubtitle(
                  title: title,
                  subtitle: subtitle!,
                  textAlign: textAlign,
                )
              else
                Text(
                  title,
                  textAlign: textAlign,
                  style: AppTextStyles.arabicBold22.copyWith(
                    color: AppColors.gray950,
                  ),
                ),
              if (content != null) ...[
                SizedBox(height: contentSpacing),
                content!,
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: primaryButtonText,
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      buttonHeight: _buttonHeight,
                      borderRadius: _buttonRadius,
                      horizontalPadding: _buttonHorizontalPadding,
                      textStyle: AppTextStyles.arabicBold16,
                      onPressed: () {
                        if (closeOnPrimary) Navigator.of(context).pop();
                        onPrimaryPressed?.call();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: secondaryButtonText,
                      type: secondaryButtonType,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      buttonHeight: _buttonHeight,
                      borderRadius: _buttonRadius,
                      horizontalPadding: _buttonHorizontalPadding,
                      textStyle: AppTextStyles.arabicBold16,
                      backgroundColor: secondaryBackgroundColor,
                      foregroundColor: secondaryForegroundColor,
                      borderColor: secondaryBorderColor,
                      onPressed: () {
                        if (closeOnSecondary) Navigator.of(context).pop();
                        onSecondaryPressed?.call();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
