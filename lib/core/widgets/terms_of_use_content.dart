import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/terms_document_model.dart';
import 'package:flutter/material.dart';

/// Shared terms copy used by [AppPrivacyPolicyDialog] and the terms screen.
class TermsOfUseContent extends StatelessWidget {
  const TermsOfUseContent({
    super.key,
    this.sections = const [],
    this.showAgreementHeader = false,
    this.acceptedAtLabel,
    this.version,
    this.updatedAtLabel,
    this.padding = EdgeInsets.zero,
  });

  final List<TermsSectionModel> sections;
  final bool showAgreementHeader;
  final String? acceptedAtLabel;
  final int? version;
  final String? updatedAtLabel;
  final EdgeInsetsGeometry padding;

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
            if ((acceptedAtLabel ?? '').isNotEmpty)
              Text(
                'لقد قمت بالموافقة على هذه الشروط عند إنشاء حسابك في $acceptedAtLabel',
                textAlign: TextAlign.right,
                style: headerStyle,
              ),
            if (version != null || (updatedAtLabel ?? '').isNotEmpty)
              Text(
                [
                  if (version != null) 'الإصدار الحالي: $version',
                  if ((updatedAtLabel ?? '').isNotEmpty)
                    'تاريخ آخر تحديث: $updatedAtLabel',
                ].join(' - '),
                textAlign: TextAlign.right,
                style: headerStyle,
              ),
            const SizedBox(height: 16),
          ],
          for (var i = 0; i < sections.length; i++) ...[
            Text(
              sections[i].title,
              textAlign: TextAlign.right,
              style: titleStyle,
            ),
            const SizedBox(height: 4),
            Text(
              sections[i].content,
              textAlign: TextAlign.right,
              style: bodyStyle,
            ),
            if (i != sections.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
