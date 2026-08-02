import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum MoreDetailsCardState { defaultState, noValues }

class MoreDetailsCard extends StatelessWidget {
  const MoreDetailsCard({
    super.key,
    this.state = MoreDetailsCardState.defaultState,
    this.contactNumber = '+963 9999 999 999',
    this.itemTypes = const [
      'الأطعمة و المشروبات',
      'الألبسة و الاكسسوارات',
      'الإلكترونيات و الأدوات',
    ],
    this.packagesLabel = 'حزمة واحدة',
    this.itemValueLabel = 'أقل من 1000 ل.س',
    this.totalWeightLabel = 'أقل من 10 كغ',
    this.handlingInstructions = const ['عنصر هش', 'حساس لدرجة الحرارة', 'عربة'],
    this.couponCode = 'FIRSTMOVE',
    this.couponDiscountLabel = 'حسم 30%',
  });

  final MoreDetailsCardState state;
  final String contactNumber;
  final List<String> itemTypes;
  final String packagesLabel;
  final String? itemValueLabel;
  final String? totalWeightLabel;
  final List<String> handlingInstructions;
  final String? couponCode;
  final String? couponDiscountLabel;

  bool get _isEmpty => state == MoreDetailsCardState.noValues;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          _DetailRow(
            iconAsset: AppAssets.orderDetailsPhoneIcon,
            title: 'رقم التواصل',
            trailingValue: contactNumber,
            trailingIsLtr: true,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            iconAsset: AppAssets.orderDetailsTypesIcon,
            title: 'أنواع الأغراض',
            trailingValue: _isEmpty || itemTypes.isEmpty ? 'لا يوجد' : null,
            isPlaceholder: _isEmpty || itemTypes.isEmpty,
            checklist: _isEmpty ? const [] : itemTypes,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            iconAsset: AppAssets.orderDetailsPackagesIcon,
            title: 'عدد الحزم',
            trailingValue: packagesLabel,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            iconAsset: AppAssets.orderDetailsMoneyIcon,
            title: 'قيمة الأغراض',
            trailingValue: _isEmpty || itemValueLabel == null
                ? 'غير محدد'
                : itemValueLabel!,
            isPlaceholder: _isEmpty || itemValueLabel == null,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            iconAsset: AppAssets.orderDetailsWeightIcon,
            title: 'الوزن الكلي',
            trailingValue: _isEmpty || totalWeightLabel == null
                ? 'غير محدد'
                : totalWeightLabel!,
            isPlaceholder: _isEmpty || totalWeightLabel == null,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            iconAsset: AppAssets.orderDetailsInstructionsIcon,
            title: 'تعليمات التعامل',
            trailingValue: _isEmpty || handlingInstructions.isEmpty
                ? 'لا يوجد'
                : null,
            isPlaceholder: _isEmpty || handlingInstructions.isEmpty,
            checklist: _isEmpty ? const [] : handlingInstructions,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            iconAsset: AppAssets.orderDetailsCouponIcon,
            title: 'استخدام كوبون',
            trailingValue: _isEmpty || couponCode == null
                ? 'لا يوجد'
                : couponCode!,
            isPlaceholder: _isEmpty || couponCode == null,
            checklist:
                !_isEmpty &&
                    couponDiscountLabel != null &&
                    couponDiscountLabel!.isNotEmpty
                ? [couponDiscountLabel!]
                : const [],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.iconAsset,
    required this.title,
    this.trailingValue,
    this.checklist = const [],
    this.isPlaceholder = false,
    this.trailingIsLtr = false,
  });

  final String iconAsset;
  final String title;
  final String? trailingValue;
  final List<String> checklist;
  final bool isPlaceholder;
  final bool trailingIsLtr;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(iconAsset, width: 20, height: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.primary800,
                  ),
                ),
              ),
              if (trailingValue != null) ...[
                const SizedBox(width: 8),
                Text(
                  trailingValue!,
                  textDirection: trailingIsLtr
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                  textAlign: trailingIsLtr ? TextAlign.left : TextAlign.right,
                  style: AppTextStyles.arabicRegular12.copyWith(
                    color: isPlaceholder
                        ? AppColors.gray400
                        : AppColors.primary600,
                  ),
                ),
              ],
            ],
          ),
          if (checklist.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final item in checklist)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      AppAssets.orderDetailsCheckCircleIcon,
                      width: 12,
                      height: 12,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.arabicRegular12.copyWith(
                          color: AppColors.primary600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
