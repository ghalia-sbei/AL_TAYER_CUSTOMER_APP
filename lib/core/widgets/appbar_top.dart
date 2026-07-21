import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AppBarTop extends StatelessWidget implements PreferredSizeWidget {
  const AppBarTop({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.trailing,
    this.bottom,
    this.bottomHeight = 0,
    this.height = 56,
    this.backgroundColor = AppColors.gray100,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final Widget? trailing;
  final Widget? bottom;
  final double bottomHeight;
  final double height;
  final Color backgroundColor;
  final EdgeInsets padding;

  @override
  Size get preferredSize => Size.fromHeight(height + bottomHeight);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: Padding(
                padding: padding,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child:
                          titleWidget ??
                          Text(
                            title ?? '',
                            style: AppTextStyles.arabicBold14.copyWith(
                              color: AppColors.primary950,
                            ),
                          ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: leading ?? const SizedBox.shrink(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: trailing ?? const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
            if (bottom != null) SizedBox(height: bottomHeight, child: bottom),
          ],
        ),
      ),
    );
  }
}
