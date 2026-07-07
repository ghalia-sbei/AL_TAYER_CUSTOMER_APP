import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppCounter extends StatelessWidget {
  const AppCounter({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int? max;

  bool get canIncrement => max == null || value < max!;
  bool get canDecrement => value > min;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CounterButton(
          icon: Icons.add_rounded,
          backgroundColor: AppColors.primary500,
          isEnabled: canIncrement,
          onTap: () => onChanged(value + 1),
        ),
        const SizedBox(width: 18),
        Text(
          '$value',
          style: AppTextStyles.arabicBold14.copyWith(
            color: AppColors.primary500,
          ),
        ),
        const SizedBox(width: 18),
        _CounterButton(
          icon: Icons.remove_rounded,
          backgroundColor: AppColors.gray200,
          isEnabled: canDecrement,
          onTap: () => onChanged(value - 1),
        ),
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({
    required this.icon,
    required this.backgroundColor,
    required this.isEnabled,
    required this.onTap,
  });

  final IconData icon;
  final Color backgroundColor;
  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEnabled ? 1 : 0.5,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          height: 48,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 24, color: AppColors.white),
        ),
      ),
    );
  }
}
