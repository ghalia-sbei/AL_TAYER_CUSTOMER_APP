import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ContactNumberSheet extends StatefulWidget {
  const ContactNumberSheet({super.key, this.initialPhone = ''});

  final String initialPhone;

  static Future<String?> show(
    BuildContext context, {
    String initialPhone = '',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.gray100,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => ContactNumberSheet(initialPhone: initialPhone),
    );
  }

  @override
  State<ContactNumberSheet> createState() => _ContactNumberSheetState();
}

class _ContactNumberSheetState extends State<ContactNumberSheet> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String get _localDigits {
    var digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('963')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return digits;
  }

  String get _displayPhone {
    final digits = _localDigits;
    if (digits.isEmpty) return '';
    return '+963 $digits';
  }

  void _onUpdatePressed() {
    if (_localDigits.length != 9) {
      AppSnackbar.show(
        context,
        text: 'يجب أن يتكون رقم الهاتف من 9 أرقام',
        type: AppSnackbarType.error,
      );
      return;
    }
    Navigator.of(context).pop(_displayPhone);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + safeBottom + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'رقم التواصل',
              textAlign: TextAlign.right,
              style: AppTextStyles.arabicBold22.copyWith(
                color: AppColors.gray950,
              ),
            ),
            const SizedBox(height: 16),
            AppPhoneTextField(
              controller: _phoneController,
              showLabel: false,
              showSupportingText: false,
              countryCode: '+963',
              countryFlag: SvgPicture.asset(
                AppAssets.flagIcon,
                width: 20,
                height: 14,
              ),
              hintText: 'رقم الهاتف',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'تحديث',
              type: AppButtonType.primary,
              size: AppButtonSize.large,
              isExpanded: true,
              textStyle: AppTextStyles.arabicBold18,
              onPressed: _onUpdatePressed,
            ),
          ],
        ),
      ),
    );
  }
}
