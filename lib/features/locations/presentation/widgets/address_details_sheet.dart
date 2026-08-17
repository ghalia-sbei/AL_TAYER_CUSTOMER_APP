import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AddressDetailsSheet extends StatefulWidget {
  const AddressDetailsSheet({
    super.key,
    required this.nameController,
    required this.floorController,
    required this.phoneController,
    required this.contactNameController,
    required this.isDefault,
    required this.saveAddress,
    required this.onDefaultChanged,
    required this.onSaveAddressChanged,
    this.showStopContactFields = false,
    this.isExpanded = false,
    this.onExpandedChanged,
    this.isSubmitting = false,
    this.onSubmitPressed,
    this.maxHeight,
  });

  final TextEditingController nameController;
  final TextEditingController floorController;
  final TextEditingController phoneController;
  final TextEditingController contactNameController;
  final bool isDefault;
  final bool saveAddress;
  final ValueChanged<bool> onDefaultChanged;
  final ValueChanged<bool> onSaveAddressChanged;
  /// Home points-card flow: floor, phone, contact name, save toggle.
  final bool showStopContactFields;
  final bool isExpanded;
  final ValueChanged<bool>? onExpandedChanged;
  final bool isSubmitting;
  final VoidCallback? onSubmitPressed;
  final double? maxHeight;

  @override
  State<AddressDetailsSheet> createState() => _AddressDetailsSheetState();
}

class _AddressDetailsSheetState extends State<AddressDetailsSheet> {
  void _setExpanded(bool value) {
    if (!widget.showStopContactFields) return;
    widget.onExpandedChanged?.call(value);
  }

  Widget _toggleRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicRegular14.copyWith(
              color: AppColors.gray950,
            ),
          ),
        ),
        const SizedBox(width: 12),
        AppToggle(
          state: value ? AppToggleState.active : AppToggleState.inactive,
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final showExtraFields =
        widget.showStopContactFields && widget.isExpanded;

    final fields = <Widget>[
      Text(
        'تفاصيل العنوان',
        textAlign: TextAlign.right,
        style: AppTextStyles.arabicBold22.copyWith(
          color: AppColors.gray950,
        ),
      ),
      const SizedBox(height: 12),
      AppTextField(
        controller: widget.nameController,
        showLabel: false,
        showSupportingText: false,
        hintText: 'اسم العنوان',
        width: double.infinity,
      ),
      if (showExtraFields) ...[
        const SizedBox(height: 10),
        AppTextField(
          controller: widget.floorController,
          showLabel: false,
          showSupportingText: false,
          hintText: 'رقم الطابق أو رقم المبنى',
          width: double.infinity,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
        ),
        const SizedBox(height: 10),
        AppPhoneTextField(
          controller: widget.phoneController,
          showLabel: false,
          showSupportingText: false,
          hintText: 'رقم الهاتف',
          countryFlag: SvgPicture.asset(
            AppAssets.flagIcon,
            width: 20,
            height: 14,
          ),
        ),
        const SizedBox(height: 10),
        AppTextField(
          controller: widget.contactNameController,
          showLabel: false,
          showSupportingText: false,
          hintText: 'اسم التواصل',
          width: double.infinity,
        ),
      ],
      if (!widget.showStopContactFields || showExtraFields) ...[
        const SizedBox(height: 16),
        _toggleRow(
          label: 'تعيين كعنوان افتراضي',
          value: widget.isDefault,
          onChanged: widget.onDefaultChanged,
        ),
      ],
      if (showExtraFields) ...[
        const SizedBox(height: 12),
        _toggleRow(
          label: 'حفظ العنوان',
          value: widget.saveAddress,
          onChanged: widget.onSaveAddressChanged,
        ),
      ],
    ];

    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.delta.dy < -6) _setExpanded(true);
        if (details.delta.dy > 6) _setExpanded(false);
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          color: AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: widget.maxHeight ?? double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.showStopContactFields) ...[
                    Center(
                      child: GestureDetector(
                        onTap: () => _setExpanded(!widget.isExpanded),
                        child: Icon(
                          widget.isExpanded
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.keyboard_arrow_up_rounded,
                          color: AppColors.primary500,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ] else
                    const SizedBox(height: 8),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: fields,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    text: 'تأكيد',
                    type: AppButtonType.primary,
                    size: AppButtonSize.large,
                    isExpanded: true,
                    textStyle: AppTextStyles.arabicBold18,
                    state: widget.isSubmitting
                        ? AppButtonState.disabled
                        : AppButtonState.enabled,
                    onPressed: widget.onSubmitPressed,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
