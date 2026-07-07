import 'package:flutter/material.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';

class AppBarSegmentedTabs extends StatelessWidget {
  const AppBarSegmentedTabs({
    super.key,
    required this.selectedIndex,
    required this.labels,
    required this.onChanged,
  });

  final int selectedIndex;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(labels.length, (index) {
        final bool isSelected = selectedIndex == index;

        return Expanded(
          child: InkWell(
            onTap: () => onChanged(index),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  top: const BorderSide(color: AppColors.gray100),
                  bottom: BorderSide(
                    color: isSelected
                        ? AppColors.primary300
                        : AppColors.gray100,
                    width: isSelected ? 2 : 1,
                  ),
                  right: index == 0
                      ? const BorderSide(color: AppColors.gray100)
                      : BorderSide.none,
                ),
              ),
              child: Text(
                labels[index],
                style: AppTextStyles.arabicBold14.copyWith(
                  color: isSelected ? AppColors.primary500 : AppColors.gray500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
