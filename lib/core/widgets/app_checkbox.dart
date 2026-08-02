import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.size = 16,
    this.hitExtent = 44,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;
  final double hitExtent;

  bool get isEnabled => onChanged != null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      enabled: isEnabled,
      child: InkWell(
        onTap: isEnabled ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: hitExtent,
          height: hitExtent,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: value ? AppColors.primary500 : AppColors.white,
                borderRadius: BorderRadius.circular(4),
                border: value
                    ? null
                    : Border.all(color: AppColors.gray400, width: 1.5),
              ),
              child: value
                  ? Icon(
                      Icons.check_rounded,
                      size: size * 0.75,
                      color: AppColors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
