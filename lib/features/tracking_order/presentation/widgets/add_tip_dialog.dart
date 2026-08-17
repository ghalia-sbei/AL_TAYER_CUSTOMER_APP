import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/amount_field.dart';
import 'package:flutter/material.dart';

class AddTipDialog {
  AddTipDialog._();

  static const maxTip = 500;
  static const orderBaseTotal = 70;

  static Future<void> show(
    BuildContext context, {
    int initialAmount = 0,
    int orderTotal = orderBaseTotal,
    VoidCallback? onBack,
    ValueChanged<int>? onConfirmed,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _AddTipDialog(
        initialAmount: initialAmount,
        orderTotal: orderTotal,
        onBack: onBack,
        onConfirmed: onConfirmed,
      ),
    );
  }
}

class _AddTipDialog extends StatefulWidget {
  const _AddTipDialog({
    required this.initialAmount,
    required this.orderTotal,
    this.onBack,
    this.onConfirmed,
  });

  final int initialAmount;
  final int orderTotal;
  final VoidCallback? onBack;
  final ValueChanged<int>? onConfirmed;

  @override
  State<_AddTipDialog> createState() => _AddTipDialogState();
}

class _AddTipDialogState extends State<_AddTipDialog> {
  late final TextEditingController _amountController;
  var _hasError = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.initialAmount > 0 ? '${widget.initialAmount}' : '',
    );
    _amountController.addListener(() {
      if (_hasError) setState(() => _hasError = false);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  int get _tipAmount => int.tryParse(_amountController.text.trim()) ?? 0;

  int get _grandTotal => widget.orderTotal + _tipAmount;

  bool get _isOverMax => _tipAmount > AddTipDialog.maxTip;

  void _confirm() {
    final amount = _tipAmount;
    if (amount <= 0 || amount > AddTipDialog.maxTip) {
      setState(() => _hasError = true);
      return;
    }
    Navigator.of(context).pop();
    widget.onConfirmed?.call(amount);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: CustomDialog(
        title: 'أضف إكرامية',
        subtitle: 'ممكن أن تصل الإكرامية لـ ${AddTipDialog.maxTip} ل.س',
        textAlign: TextAlign.right,
        closeOnPrimary: false,
        content: Column(
          children: [
            AmountField(
              controller: _amountController,
              hasError: _hasError || _isOverMax,
              label: 'أدخل الإكرامية:',
              placeholder: 'اضغط هنا',
            ),
            if (_hasError || _isOverMax) ...[
              const SizedBox(height: 8),
              Text(
                _isOverMax
                    ? 'الحد الأقصى للإكرامية ${AddTipDialog.maxTip} ل.س'
                    : 'أدخل مبلغ إكرامية صالح',
                textAlign: TextAlign.center,
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.error500,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text.rich(
                TextSpan(
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: AppColors.gray400,
                  ),
                  children: [
                    const TextSpan(text: 'سيصبح المبلغ الكلي '),
                    TextSpan(
                      text: '$_grandTotal ل.س',
                      style: AppTextStyles.arabicRegular14.copyWith(
                        color: AppColors.primary800,
                      ),
                    ),
                    const TextSpan(text: ' (مع الضريبة)'),
                  ],
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ),
          ],
        ),
        primaryButtonText: 'تأكيد',
        secondaryButtonText: 'عودة',
        onPrimaryPressed: _confirm,
        onSecondaryPressed: () => widget.onBack?.call(),
      ),
    );
  }
}
