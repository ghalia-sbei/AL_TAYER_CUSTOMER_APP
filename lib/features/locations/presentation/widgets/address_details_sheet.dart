import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AddressDetailsSheet extends StatelessWidget {
  const AddressDetailsSheet({
    super.key,
    required this.scrollController,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.nameController,
    required this.floorController,
    required this.phoneController,
    required this.contactController,
    required this.isDefault,
    required this.onDefaultChanged,
    this.isEditMode = false,
    this.onSubmitPressed,
  });

  final ScrollController scrollController;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final TextEditingController nameController;
  final TextEditingController floorController;
  final TextEditingController phoneController;
  final TextEditingController contactController;
  final bool isDefault;
  final ValueChanged<bool> onDefaultChanged;
  final bool isEditMode;
  final VoidCallback? onSubmitPressed;

  static const double collapsedSize = 0.36;
  static const double expandedSize = 0.64;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleExpand,
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_down_rounded
                      : Icons.keyboard_arrow_up_rounded,
                  color: AppColors.primary500,
                  size: 20,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                children: [
                  Text(
                    'تفاصيل العنوان',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: nameController,
                    showLabel: false,
                    showSupportingText: false,
                    hintText: 'اسم العنوان',
                    width: double.infinity,
                  ),
                  if (isExpanded) ...[
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: floorController,
                      showLabel: false,
                      showSupportingText: false,
                      hintText: 'رقم الطابق أو رقم المبنى',
                      width: double.infinity,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppPhoneTextField(
                        controller: phoneController,
                        showLabel: false,
                        showSupportingText: false,
                        countryCode: '+963',
                        countryFlag: SvgPicture.asset(
                          AppAssets.flagIcon,
                          width: 20,
                          height: 14,
                        ),
                        hintText: 'رقم الهاتف',
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: contactController,
                      showLabel: false,
                      showSupportingText: false,
                      hintText: 'اسم التواصل',
                      width: double.infinity,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'تعيين كعنوان افتراضي',
                            textAlign: TextAlign.right,
                            style: AppTextStyles.arabicRegular14.copyWith(
                              color: AppColors.gray950,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        AppToggle(
                          state: isDefault
                              ? AppToggleState.active
                              : AppToggleState.inactive,
                          onChanged: onDefaultChanged,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  AppButton(
                    text: isEditMode ? 'تعديل' : 'إضافة',
                    type: AppButtonType.primary,
                    size: AppButtonSize.large,
                    isExpanded: true,
                    textStyle: AppTextStyles.arabicBold18,
                    onPressed: onSubmitPressed,
                  ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
