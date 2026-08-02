import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

enum PaymentInfoCardState { simple, cash, mtn, invoice, wallet }

class PaymentInfoLine {
  const PaymentInfoLine({required this.label, required this.value});

  final String label;
  final String value;
}

class PaymentInfoCard extends StatelessWidget {
  const PaymentInfoCard({
    super.key,
    this.state = PaymentInfoCardState.wallet,
    this.breakdownLines = const [
      PaymentInfoLine(label: 'قيمة التوصيل', value: '50.00 ل.س'),
      PaymentInfoLine(label: 'محطة توقف إضافية', value: '30.00 ل.س'),
      PaymentInfoLine(label: 'استخدام كوبون', value: '-30.00 ل.س'),
      PaymentInfoLine(label: 'حقيبة حرارية', value: 'مجاناً'),
    ],
    this.deliveryValue = '50.00 ل.س',
    this.totalAmount = '50.00 ل.س',
    this.paymentMethodLabel,
    this.accountNumber,
    this.cashResponsibleLabel,
    this.onInvoicePressed,
  });

  final PaymentInfoCardState state;
  final List<PaymentInfoLine> breakdownLines;
  final String deliveryValue;
  final String totalAmount;
  final String? paymentMethodLabel;
  final String? accountNumber;
  final String? cashResponsibleLabel;
  final VoidCallback? onInvoicePressed;

  String get _methodLabel {
    if (paymentMethodLabel != null) return paymentMethodLabel!;
    return switch (state) {
      PaymentInfoCardState.simple ||
      PaymentInfoCardState.wallet ||
      PaymentInfoCardState.invoice => 'محفظة',
      PaymentInfoCardState.cash => 'كاش',
      PaymentInfoCardState.mtn => 'MTN CASH',
    };
  }

  bool get _showFullBreakdown => state != PaymentInfoCardState.simple;

  bool get _showInvoiceButton => state == PaymentInfoCardState.invoice;

  @override
  Widget build(BuildContext context) {
    final lines = _showFullBreakdown
        ? breakdownLines
        : [PaymentInfoLine(label: 'قيمة التوصيل', value: deliveryValue)];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.gray50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < lines.length; i++) ...[
              _PaymentRow(label: lines[i].label, value: lines[i].value),
              if (i < lines.length - 1) const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            _PaymentRow(
              label: 'المبلغ الكلي',
              value: totalAmount,
              emphasize: true,
            ),
            const SizedBox(height: 8),
            _PaymentRow(
              label: 'طريقة الدفع',
              value: _methodLabel,
              emphasize: true,
            ),
            if (state == PaymentInfoCardState.mtn) ...[
              const SizedBox(height: 8),
              _PaymentRow(
                label: 'رقم الحساب',
                value: accountNumber ?? '+963 9999 999 999',
              ),
            ],
            if (state == PaymentInfoCardState.cash) ...[
              const SizedBox(height: 8),
              _PaymentRow(
                label: 'المسؤول عن الدفع',
                value:
                    cashResponsibleLabel ?? 'دمشق، شارع الثورة، البناء البدين',
              ),
            ],
            if (_showInvoiceButton) ...[
              const SizedBox(height: 12),
              AppButton(
                text: 'الحصول على فاتورة',
                type: AppButtonType.primary,
                size: AppButtonSize.medium,
                isExpanded: true,
                onPressed: onInvoicePressed,
                borderRadius: 8,
                textStyle: AppTextStyles.arabicBold16,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextStyles.arabicRegular12.copyWith(
      color: AppColors.gray950,
    );
    final valueStyle = emphasize
        ? AppTextStyles.arabicBold12.copyWith(color: AppColors.accent500)
        : AppTextStyles.arabicRegular12.copyWith(color: AppColors.accent500);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label:', style: labelStyle),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value, textAlign: TextAlign.left, style: valueStyle),
        ),
      ],
    );
  }
}
