import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppRadioButton<T> extends StatelessWidget {
  const AppRadioButton({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.size = 16,
    this.hitExtent = 44,
  });

  final T value;
  final T groupValue;
  final ValueChanged<T>? onChanged;
  final double size;
  final double hitExtent;

  bool get isSelected => value == groupValue;
  bool get isEnabled => onChanged != null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: isSelected,
      enabled: isEnabled,
      child: InkWell(
        onTap: isEnabled ? () => onChanged!(value) : null,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: hitExtent,
          height: hitExtent,
          child: Center(
            child: Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary500 : AppColors.gray300,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primary500,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
