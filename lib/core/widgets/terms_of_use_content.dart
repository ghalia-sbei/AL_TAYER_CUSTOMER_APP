import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Shared terms copy used by [AppPrivacyPolicyDialog] and the terms screen.
class TermsOfUseContent extends StatelessWidget {
  const TermsOfUseContent({
    super.key,
    this.showAgreementHeader = false,
    this.padding = EdgeInsets.zero,
  });

  final bool showAgreementHeader;
  final EdgeInsetsGeometry padding;

  static const String section1Title = 'أولاً: أحكام عامة وتعريفات';
  static const String section1Body =
      'المنصة: يُقصد بها التطبيقات البرمجية للهواتف المحمولة ولوحة التحكم المركزية المخصصة لربط مقدمي خدمات الشحن بالعملاء.\n\n'
      'السائق (مقدم الخدمة): هو الفرد المستقل الذي يقوم بالتسجيل في المنصة لتقديم خدمات نقل وتوصيل البضائع للعملاء باستخدام مركبة مطابقة للمعايير.\n\n'
      'العميل: هو أي فرد أو جهة تجارية (متجر B2B) يقوم بطلب خدمة نقل البضائع عبر التطبيق.\n\n'
      'طبيعة الخدمة: المنصة هي بيئة تقنية وسيطة لربط العملاء بالسائقين، ولا تصنف كشركة نقل عامة؛ حيث يلتزم السائقون بالعمل كمتعاقدين مستقلين ولهم حرية التحكم بحالة التوفر للعمل (Online/Offline)';

  static const String section2Title =
      'ثانياً: القواعد المالية ونظام المحفظة والعمولات';
  static const String section2Body =
      '1. عمولة المنصة وسقف الائتمان:\n'
      'تقتطع المنصة عمولة تشغيلية محددة بـ 1% تلقائياً من محفظة السائق الرقمية عن كل رحلة يتم إنجازها.\n'
      'يتم تطبيق نظام "سقف الائتمان الصارم" (Credit Limit Lock)؛ في حال وصول رصيد محفظة السائق للحد الأدنى لتغطية العمولات، أو تجاوز الذمم النقدية المستحقة للمنصة قيمة الوديعة التأمينية، يتم تقييد الحساب فوراً.\n'
      '2. آلية تقييد وفك المحفظة:\n'
      'عند تجاوز سقف الائتمان، يتم تطبيق (Cash Order Restriction) تلقائياً، حيث يُحجب عن السائق استقبال الطلبات النقدية، ويُسمح له فقط باستقبال طلبات الشركات والأفراد المدفوعة مسبقاً عبر محفظة التطبيق الرقمية (Wallet Orders).\n'
      'يحق للسائق الدخول والخروج من هذا التقييد بشكل طبيعي وعادي بمجرد شحن رصيد محفظته فوق الحد الأدنى المطلوب دون أن يؤثر ذلك على سجل حسابة التراكمي.';

  static const String agreementLine1 =
      'لقد قمت بالموافقة على هذه الشروط عند إنشاء حسابك في 12/07/2026';
  static const String agreementLine2 =
      'الإصدار الحالي: 1.0 - تاريخ آخر تحديث: 01/01/2026';

  static TextStyle get titleStyle => AppTextStyles.arabicBold16.copyWith(
    color: AppColors.primary500,
    height: 1.6,
  );

  static TextStyle get bodyStyle => AppTextStyles.arabicRegular14.copyWith(
    color: AppColors.gray400,
    height: 1.6,
  );

  static TextStyle get headerStyle => AppTextStyles.arabicBold12.copyWith(
    color: AppColors.accent500,
    height: 1.6,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showAgreementHeader) ...[
            Text(
              agreementLine1,
              textAlign: TextAlign.right,
              style: headerStyle,
            ),
            Text(
              agreementLine2,
              textAlign: TextAlign.right,
              style: headerStyle,
            ),
            const SizedBox(height: 16),
          ],
          Text(section1Title, textAlign: TextAlign.right, style: titleStyle),
          const SizedBox(height: 4),
          Text(section1Body, textAlign: TextAlign.right, style: bodyStyle),
          const SizedBox(height: 12),
          Text(section2Title, textAlign: TextAlign.right, style: titleStyle),
          const SizedBox(height: 4),
          Text(section2Body, textAlign: TextAlign.right, style: bodyStyle),
        ],
      ),
    );
  }
}
