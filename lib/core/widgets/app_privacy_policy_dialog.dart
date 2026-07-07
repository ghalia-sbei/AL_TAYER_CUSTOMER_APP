import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

class AppPrivacyPolicyDialog extends StatelessWidget {
  const AppPrivacyPolicyDialog({super.key, required this.onAgree});

  final VoidCallback onAgree;

  static const String _section1Title = 'أولاً: أحكام عامة وتعريفات';
  static const String _section1Body =
      'المنصة: يُقصد بها التطبيقات البرمجية للهواتف المحمولة ولوحة التحكم المركزية المخصصة لربط مقدمي خدمات الشحن بالعملاء.\n\n'
      'السائق (مقدم الخدمة): هو الفرد المستقل الذي يقوم بالتسجيل في المنصة لتقديم خدمات نقل وتوصيل البضائع للعملاء باستخدام مركبة مطابقة للمعايير.\n\n'
      'العميل: هو أي فرد أو جهة تجارية (متجر B2B) يقوم بطلب خدمة نقل البضائع عبر التطبيق.\n\n'
      'طبيعة الخدمة: المنصة هي بيئة تقنية وسيطة لربط العملاء بالسائقين، ولا تصنف كشركة نقل عامة؛ حيث يلتزم السائقون بالعمل كمتعاقدين مستقلين ولهم حرية التحكم بحالة التوفر للعمل (Online/Offline)';

  static const String _section2Title =
      'ثانياً: القواعد المالية ونظام المحفظة والعمولات';
  static const String _section2Body =
      '1. عمولة المنصة وسقف الائتمان:\n'
      'تقتطع المنصة عمولة تشغيلية محددة بـ 1% تلقائياً من محفظة السائق الرقمية عن كل رحلة يتم إنجازها.\n'
      'يتم تطبيق نظام "سقف الائتمان الصارم" (Credit Limit Lock)؛ في حال وصول رصيد محفظة السائق للحد الأدنى لتغطية العمولات، أو تجاوز الذمم النقدية';

  TextStyle get _titleStyle => AppTextStyles.arabicBold16.copyWith(
    color: AppColors.primary500,
    height: 1.6,
  );

  TextStyle get _bodyStyle => AppTextStyles.arabicRegular14.copyWith(
    color: AppColors.gray400,
    height: 1.6,
  );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'شروط الاستخدام',
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _section1Title,
                          textAlign: TextAlign.right,
                          style: _titleStyle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _section1Body,
                          textAlign: TextAlign.right,
                          style: _bodyStyle,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _section2Title,
                          textAlign: TextAlign.right,
                          style: _titleStyle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _section2Body,
                          textAlign: TextAlign.right,
                          style: _bodyStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'أوافق',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      buttonHeight: 36,
                      borderRadius: 8,
                      horizontalPadding: 12,
                      onPressed: () {
                        Navigator.of(context).pop();
                        onAgree();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: 'تراجع',
                      type: AppButtonType.secondary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      buttonHeight: 36,
                      borderRadius: 8,
                      horizontalPadding: 12,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
