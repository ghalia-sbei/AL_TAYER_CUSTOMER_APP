import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/payment_option_tile.dart';
import 'package:flutter/material.dart';

enum PaymentMethod { mtnCash, electronic }

class PaymentMethodSheetResult {
  const PaymentMethodSheetResult({required this.method});

  final PaymentMethod method;
}

class PaymentMethodSheet extends StatefulWidget {
  const PaymentMethodSheet({super.key, this.initialMethod});

  final PaymentMethod? initialMethod;

  static Future<PaymentMethodSheetResult?> show(
    BuildContext context, {
    PaymentMethod? initialMethod,
  }) {
    return showModalBottomSheet<PaymentMethodSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PaymentMethodSheet(initialMethod: initialMethod),
    );
  }

  @override
  State<PaymentMethodSheet> createState() => _PaymentMethodSheetState();
}

class _PaymentMethodSheetState extends State<PaymentMethodSheet> {
  late PaymentMethod _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialMethod ?? PaymentMethod.mtnCash;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'طريقة الدفع',
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 16),
              PaymentOptionTile(
                title: 'كاش MTN',
                subtitle: 'لا تحتاج سوى لرقم هاتفك',
                iconAsset: AppAssets.mtnIcon,
                state: _selected == PaymentMethod.mtnCash
                    ? PaymentOptionTileState.selected
                    : PaymentOptionTileState.defaultState,
                onTap: () => setState(() => _selected = PaymentMethod.mtnCash),
              ),
              const SizedBox(height: 10),
              PaymentOptionTile(
                title: 'الدفع الالكتروني',
                subtitle: 'بطاقة الائتمان أو الخصم الفوري',
                iconAsset: AppAssets.cardIcon,
                state: _selected == PaymentMethod.electronic
                    ? PaymentOptionTileState.selected
                    : PaymentOptionTileState.defaultState,
                onTap: () =>
                    setState(() => _selected = PaymentMethod.electronic),
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'تأكيد',
                type: AppButtonType.primary,
                size: AppButtonSize.large,
                isExpanded: true,
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pop(PaymentMethodSheetResult(method: _selected));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
