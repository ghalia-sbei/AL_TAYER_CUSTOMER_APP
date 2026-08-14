import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AddFavoriteDriverSheet extends StatefulWidget {
  const AddFavoriteDriverSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => const AddFavoriteDriverSheet(),
    );
  }

  @override
  State<AddFavoriteDriverSheet> createState() => _AddFavoriteDriverSheetState();
}

class _AddFavoriteDriverSheetState extends State<AddFavoriteDriverSheet> {
  final _phoneController = TextEditingController();

  bool get _hasNineDigits {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    return digits.length == 9;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 10, 24, 60 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'أضف سائق للمفضلة',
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
              maxLength: 9,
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
              text: 'إضافة',
              type: AppButtonType.primary,
              size: AppButtonSize.large,
              isExpanded: true,
              onPressed: _hasNineDigits
                  ? () =>
                        Navigator.of(context).pop(_phoneController.text.trim())
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
