import 'package:flutter/material.dart';

import 'package:al_tayer_customer_app/core/theme/app_colors.dart';

class AppStepBar extends StatelessWidget {
  const AppStepBar({
    super.key,
    required this.currentIndex,
    required this.length,
    this.activeColor = AppColors.accent500,
    this.inactiveColor = AppColors.gray300,
    this.activeWidth = 24,
    this.inactiveWidth = 12,
    this.height = 4,
    this.spacing = 4,
  });

  final int currentIndex;
  final int length;

  final Color activeColor;
  final Color inactiveColor;

  final double activeWidth;
  final double inactiveWidth;
  final double height;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.rtl,
      children: List.generate(length, (index) {
        final isActive = index == currentIndex;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: EdgeInsets.symmetric(horizontal: spacing / 2),
          width: isActive ? activeWidth : inactiveWidth,
          height: height,
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }
}
