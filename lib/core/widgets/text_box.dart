import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AppTextBox extends StatelessWidget {
  const AppTextBox({
    super.key,
    required this.child,
    this.showInfoIcon = true,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 12, 12),
    this.borderRadius = 12,
  });

  final Widget child;
  final bool showInfoIcon;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.warning50,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.warning200),
        ),
        child: Padding(
          padding: padding,
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(top: showInfoIcon ? 4 : 0),
                child: DefaultTextStyle(
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: AppColors.warning600,
                    height: 1.6,
                  ),
                  child: child,
                ),
              ),
              if (showInfoIcon)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.info_outline,
                    size: 18,
                    color: AppColors.warning600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
