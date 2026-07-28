import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_checkbox.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/models/mtn_cash_pay_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class MtnCashPayView extends StatefulWidget {
  const MtnCashPayView({super.key, required this.args});

  final MtnCashPayArgs args;

  @override
  State<MtnCashPayView> createState() => _MtnCashPayViewState();
}

class _MtnCashPayViewState extends State<MtnCashPayView> {
  static const _countryCode = '+963';

  final _phoneController = TextEditingController();
  var _saveForNextTime = true;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String get _fullPhoneDisplay {
    final local = _phoneController.text.trim();
    if (local.isEmpty) return _countryCode;
    // Group as +963 XXX XXX XXX when possible.
    final digits = local.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer(_countryCode);
    for (var i = 0; i < digits.length; i++) {
      if (i % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  bool get _canContinue {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 9;
  }

  Future<void> _onContinuePressed() async {
    if (!_canContinue) return;

    await CustomDialog.show(
      context: context,
      title: 'هل هذا الرقم صحيح؟',
      content: Align(
        alignment: Alignment.centerRight,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            _fullPhoneDisplay,
            style: AppTextStyles.arabicBold18.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ),
      ),
      primaryButtonText: 'نعم',
      secondaryButtonText: 'تعديل',
      onPrimaryPressed: () {
        if (!mounted) return;
        context.pushNamed(RouteNames.walletMtnCashOtp, extra: widget.args);
      },
      onSecondaryPressed: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray50,
        appBar: AppBarMtnBack(
          backgroundColor: AppColors.gray50,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppTitleSubtitle(
                        title: 'جاهز للشحن؟',
                        subtitle:
                            'أدخل رقم MTN Cash المرتبط بمحفظتك لنرسل طلب تأكيد العملية',
                      ),
                      const SizedBox(height: 20),
                      AppPhoneTextField(
                        controller: _phoneController,
                        showLabel: false,
                        showSupportingText: true,
                        countryCode: _countryCode,
                        countryFlag: SvgPicture.asset(
                          AppAssets.flagIcon,
                          width: 20,
                          height: 14,
                        ),
                        hintText: 'رقم الهاتف',
                        supportingText: 'رح توصلك رسالة SMS فيها رمز التحقق',
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          AppCheckbox(
                            value: _saveForNextTime,
                            onChanged: (value) {
                              setState(() => _saveForNextTime = value);
                            },
                          ),
                          Expanded(
                            child: Text(
                              'حفظ للمرة القادمة',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.arabicRegular12.copyWith(
                                color: AppColors.primary500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _OrDivider(),
                      const SizedBox(height: 20),
                      AppButton(
                        text: 'الدفع عن طريق QR',
                        type: AppButtonType.secondary,
                        size: AppButtonSize.large,
                        isExpanded: true,
                        showIcon: true,
                        iconPosition: AppButtonIconPosition.left,
                        textStyle: AppTextStyles.arabicBold18,
                        icon: SvgPicture.asset(
                          AppAssets.qrIcon,
                          width: 22,
                          height: 22,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary500,
                            BlendMode.srcIn,
                          ),
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
              _PricingBottomPanel(
                amount: args.amount,
                tax: args.tax,
                total: args.total,
                onContinue: _canContinue ? _onContinuePressed : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.gray400, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'أو',
            style: AppTextStyles.arabicRegular12.copyWith(
              color: AppColors.gray400,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.gray400, height: 1)),
      ],
    );
  }
}

class _PricingBottomPanel extends StatelessWidget {
  const _PricingBottomPanel({
    required this.amount,
    required this.tax,
    required this.total,
    this.onContinue,
  });

  final int amount;
  final int tax;
  final int total;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gray100,
      elevation: 8,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تفاصيل التسعير',
              textAlign: TextAlign.right,
              style: AppTextStyles.arabicBold22.copyWith(
                color: AppColors.gray950,
              ),
            ),
            const SizedBox(height: 16),
            _PriceRow(label: 'المبلغ المراد شحنه', value: '$amount ل.س'),
            const SizedBox(height: 10),
            _PriceRow(label: 'الضريبة', value: '$tax ل.س'),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.gray200),
            const SizedBox(height: 12),
            _PriceRow(
              label: 'المبلغ الكلي',
              value: '$total ل.س',
              isTotal: true,
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'كمّل',
              type: AppButtonType.primary,
              size: AppButtonSize.large,
              isExpanded: true,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicRegular14.copyWith(
              color: AppColors.gray700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style:
              (isTotal
                      ? AppTextStyles.arabicBold18
                      : AppTextStyles.arabicBold14)
                  .copyWith(
                    color: isTotal ? AppColors.accent500 : AppColors.primary500,
                  ),
        ),
      ],
    );
  }
}
