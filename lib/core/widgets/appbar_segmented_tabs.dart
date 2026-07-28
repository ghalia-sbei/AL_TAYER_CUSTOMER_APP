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
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.gray200, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < labels.length; index++) ...[
            if (index > 0)
              const ColoredBox(
                color: AppColors.gray200,
                child: SizedBox(width: 1),
              ),
            Expanded(
              child: InkWell(
                onTap: () => onChanged(index),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    labels[index],
                    style: AppTextStyles.arabicBold16.copyWith(
                      color: selectedIndex == index
                          ? AppColors.primary500
                          : AppColors.gray400,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
