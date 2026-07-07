import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:flutter/material.dart';

class ConfirmPhoneNumberDialog extends StatelessWidget {
  const ConfirmPhoneNumberDialog({
    super.key,
    required this.countryCode,
    required this.phoneNumber,
    this.onConfirm,
    this.onEdit,
  });

  final String countryCode;
  final String phoneNumber;
  final VoidCallback? onConfirm;
  final VoidCallback? onEdit;

  static Future<void> show({
    required BuildContext context,
    required String countryCode,
    required String phoneNumber,
    VoidCallback? onConfirm,
    VoidCallback? onEdit,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => ConfirmPhoneNumberDialog(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
        onConfirm: onConfirm,
        onEdit: onEdit,
      ),
    );
  }

  static String formatPhoneNumber(String countryCode, String phoneNumber) {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      return countryCode;
    }

    final buffer = StringBuffer(countryCode);
    for (var index = 0; index < digits.length; index++) {
      if (index % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[index]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'هل هذا الرقم صحيح؟',
      contentSpacing: 12,
      content: Align(
        alignment: Alignment.centerRight,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            formatPhoneNumber(countryCode, phoneNumber),
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicBold18.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ),
      ),
      primaryButtonText: 'نعم',
      secondaryButtonText: 'تعديل',
      onPrimaryPressed: onConfirm,
      onSecondaryPressed: onEdit,
    );
  }
}
