import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppArrowDirection { down, up, left, right }

class AppArrow extends StatelessWidget {
  const AppArrow({
    super.key,
    required this.direction,
    this.color,
    this.size = 30,
  });

  final AppArrowDirection direction;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final IconData icon = switch (direction) {
      AppArrowDirection.down => Icons.keyboard_arrow_down_rounded,
      AppArrowDirection.up => Icons.keyboard_arrow_up_rounded,
      AppArrowDirection.left => Icons.keyboard_arrow_left_rounded,
      AppArrowDirection.right => Icons.keyboard_arrow_right_rounded,
    };

    return Icon(icon, size: size, color: color ?? AppColors.gray400);
  }
}
