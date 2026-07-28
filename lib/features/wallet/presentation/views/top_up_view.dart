import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/models/mtn_cash_pay_args.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/amount_field.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/payment_method_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TopUpView extends StatefulWidget {
  const TopUpView({super.key});

  @override
  State<TopUpView> createState() => _TopUpViewState();
}

class _TopUpViewState extends State<TopUpView> {
  static const _quickAmounts = [100, 200, 300, 400, 500, 600, 700, 800];

  final _amountController = TextEditingController();
  final _amountFocusNode = FocusNode();
  var _hasError = false;
  int? _selectedQuickAmount;

  bool get _canContinue {
    final text = _amountController.text.trim();
    final value = int.tryParse(text);
    return value != null && value > 0;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  void _onAmountChanged(String value) {
    setState(() {
      _hasError = false;
      final parsed = int.tryParse(value);
      _selectedQuickAmount = _quickAmounts.contains(parsed) ? parsed : null;
    });
  }

  void _selectQuickAmount(int amount) {
    setState(() {
      _selectedQuickAmount = amount;
      _hasError = false;
      _amountController.text = amount.toString();
      _amountController.selection = TextSelection.collapsed(
        offset: _amountController.text.length,
      );
    });
    _amountFocusNode.unfocus();
  }

  Future<void> _onContinue() async {
    if (!_canContinue) {
      setState(() => _hasError = true);
      return;
    }

    _amountFocusNode.unfocus();
    final amount = int.parse(_amountController.text.trim());
    final result = await PaymentMethodSheet.show(context);
    if (!mounted || result == null) return;

    if (result.method == PaymentMethod.mtnCash) {
      context.pushNamed(
        RouteNames.walletMtnCashPay,
        extra: MtnCashPayArgs(amount: amount),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray50,
        appBar: AppBarTitleBack(
          title: 'شحن رصيد',
          backgroundColor: AppColors.gray50,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 50),
                AmountField(
                  controller: _amountController,
                  focusNode: _amountFocusNode,
                  hasError: _hasError,
                  onChanged: _onAmountChanged,
                ),
                const SizedBox(height: 40),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _quickAmounts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.2,
                  ),
                  itemBuilder: (context, index) {
                    final amount = _quickAmounts[index];
                    final isSelected = _selectedQuickAmount == amount;
                    return AppButton(
                      text: '$amount ل.س',
                      type: AppButtonType.secondary,
                      size: AppButtonSize.medium,
                      textStyle: AppTextStyles.arabicRegular16,
                      isExpanded: true,
                      horizontalPadding: 4,
                      borderColor: isSelected
                          ? AppColors.primary500
                          : AppColors.gray200,
                      foregroundColor: isSelected
                          ? AppColors.primary500
                          : AppColors.gray950,
                      onPressed: () => _selectQuickAmount(amount),
                    );
                  },
                ),
                const Spacer(),
                AppButton(
                  text: 'كمّل',
                  type: AppButtonType.primary,
                  size: AppButtonSize.large,
                  isExpanded: true,
                  onPressed: _canContinue ? _onContinue : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
