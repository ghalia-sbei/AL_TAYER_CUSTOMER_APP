import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/add_tip_container.dart';
import 'package:flutter/material.dart';

class AddTipDialog {
  AddTipDialog._();

  static const amounts = [50, 100, 200];
  static const maxTip = 500;
  static const orderBaseTotal = 70;

  static Future<void> show(
    BuildContext context, {
    int initialAmount = 50,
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
  late int _selectedAmount;

  @override
  void initState() {
    super.initState();
    _selectedAmount = widget.initialAmount;
  }

  int get _grandTotal => widget.orderTotal + _selectedAmount;

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'أضف إكرامية',
      subtitle: 'ممكن أن تصل الإكرامية لـ ${AddTipDialog.maxTip} ل.س',
      textAlign: TextAlign.right,
      content: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            textDirection: TextDirection.rtl,
            children: [
              IntrinsicWidth(
                child: Column(
                  children: [
                    Text(
                      '$_selectedAmount',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.arabicBold32.copyWith(
                        color: AppColors.primary800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(height: 2, color: AppColors.gray200),
                  ],
                ),
              ),
              Text(
                ' ل.س',
                style: AppTextStyles.arabicBold32.copyWith(
                  color: AppColors.primary800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < AddTipDialog.amounts.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: TipChip(
                    label: '${AddTipDialog.amounts[i]} ل.س',
                    showLeadingPlus: true,
                    isSelected: _selectedAmount == AddTipDialog.amounts[i],
                    onTap: () {
                      setState(() => _selectedAmount = AddTipDialog.amounts[i]);
                    },
                  ),
                ),
              ],
            ],
          ),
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
      onPrimaryPressed: () => widget.onConfirmed?.call(_selectedAmount),
      onSecondaryPressed: () => widget.onBack?.call(),
    );
  }
}
