import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

enum FilterTagState { active, inactive }

class FilterTag extends StatelessWidget {
  const FilterTag({
    super.key,
    required this.text,
    this.state = FilterTagState.inactive,
    this.onTap,
  });

  final String text;
  final FilterTagState state;
  final VoidCallback? onTap;

  bool get _isActive => state == FilterTagState.active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _isActive ? AppColors.primary500 : AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary500, width: 1),
          ),
          child: Text(
            text,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            style:
                (_isActive
                        ? AppTextStyles.arabicBold14
                        : AppTextStyles.arabicRegular14)
                    .copyWith(
                      color: _isActive ? AppColors.white : AppColors.primary500,
                      height: 1,
                      leadingDistribution: TextLeadingDistribution.even,
                    ),
          ),
        ),
      ),
    );
  }
}
