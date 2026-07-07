import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class AppTitleSubtitle extends StatelessWidget {
  const AppTitleSubtitle({
    super.key,
    required this.title,
    required this.subtitle,
    this.textAlign = TextAlign.right,
    this.spacing = 8,
  });

  final String title;
  final String subtitle;
  final TextAlign textAlign;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: textAlign,
          style: AppTextStyles.arabicBold22.copyWith(
            color: AppColors.gray950,
          ),
        ),
        SizedBox(height: spacing),
        Text(
          subtitle,
          textAlign: textAlign,
          style: AppTextStyles.arabicRegular14.copyWith(
            color: AppColors.gray400,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
