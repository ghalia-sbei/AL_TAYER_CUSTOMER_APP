import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

enum AppTextBoxType { tip, warning, error }

class AppTextBox extends StatelessWidget {
  const AppTextBox({
    super.key,
    required this.child,
    this.type = AppTextBoxType.tip,
    this.padding = const EdgeInsets.fromLTRB(12, 6, 12, 6),
    this.borderRadius = 12,
  });

  final Widget child;
  final AppTextBoxType type;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  static const double _iconSize = 16;

  Color get _accentColor => switch (type) {
    AppTextBoxType.tip => AppColors.primary500,
    AppTextBoxType.warning => AppColors.warning600,
    AppTextBoxType.error => AppColors.error500,
  };

  Color get _backgroundColor => switch (type) {
    AppTextBoxType.tip => AppColors.primary50,
    AppTextBoxType.warning => AppColors.warning50,
    AppTextBoxType.error => AppColors.error100,
  };

  IconData get _icon => switch (type) {
    AppTextBoxType.tip || AppTextBoxType.warning => Icons.info_outline,
    AppTextBoxType.error => Icons.cancel,
  };

  @override
  Widget build(BuildContext context) {
    final textStyle = AppTextStyles.arabicRegular14.copyWith(
      color: _accentColor,
      height: 1.6,
    );
    final lineHeight = textStyle.fontSize! * (textStyle.height ?? 1);
    final iconTopPadding = ((lineHeight - _iconSize) / 2).clamp(0.0, 8.0);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: _accentColor),
        ),
        child: Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: iconTopPadding),
                child: Icon(_icon, size: _iconSize, color: _accentColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DefaultTextStyle(style: textStyle, child: child),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
