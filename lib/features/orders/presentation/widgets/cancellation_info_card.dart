import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class CancellationInfoCard extends StatelessWidget {
  const CancellationInfoCard({
    super.key,
    this.whyCancelAnswer = 'لم أعد أحتاج الخدمة حالياً',
    this.reasonAnswer = 'وجدت خدمة أخرى',
  });

  final String whyCancelAnswer;
  final String reasonAnswer;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تم إلغاء الطلب',
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicBold22.copyWith(
              color: AppColors.error500,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ليش بدك تلغي؟',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.gray700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  whyCancelAnswer,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular12.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'شو السبب؟',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.gray700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reasonAnswer,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular12.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
