import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

class PricingLineItem {
  const PricingLineItem({required this.label, required this.amountLabel});

  final String label;
  final String amountLabel;
}

class PricingDetailsSheet extends StatelessWidget {
  const PricingDetailsSheet({
    super.key,
    required this.totalLabel,
    required this.lineItems,
    required this.isExpanded,
    required this.onExpandedChanged,
    this.originalTotalLabel,
    this.onReviewPressed,
  });

  final String totalLabel;
  /// When set (e.g. after coupon), shown struck-through before [totalLabel].
  final String? originalTotalLabel;
  final List<PricingLineItem> lineItems;
  final bool isExpanded;
  final ValueChanged<bool> onExpandedChanged;
  final VoidCallback? onReviewPressed;

  void _setExpanded(bool value) => onExpandedChanged(value);

  Widget _totalAmount() {
    final newStyle = AppTextStyles.arabicBold18.copyWith(
      color: AppColors.accent500,
    );
    final oldStyle = AppTextStyles.arabicRegular14.copyWith(
      color: AppColors.gray400,
      decoration: TextDecoration.lineThrough,
      decorationColor: AppColors.gray400,
    );

    final original = originalTotalLabel?.trim();
    if (original == null || original.isEmpty || original == totalLabel) {
      return Text(totalLabel, style: newStyle);
    }

    // RTL: first child is on the right — show new price, then struck-out old.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(totalLabel, style: newStyle),
        const SizedBox(width: 8),
        Text(original, style: oldStyle),
      ],
    );
  }

  Widget _priceRow({
    required String label,
    required String amount,
    required Color amountColor,
    bool isTotal = false,
    Widget? amountWidget,
  }) {
    final labelStyle = AppTextStyles.arabicRegular14.copyWith(
      color: AppColors.gray700,
    );
    final amountStyle = isTotal
        ? AppTextStyles.arabicBold18.copyWith(color: amountColor)
        : AppTextStyles.arabicBold14.copyWith(color: amountColor);

    return Row(
      children: [
        Expanded(
          child: Text(label, textAlign: TextAlign.right, style: labelStyle),
        ),
        const SizedBox(width: 12),
        amountWidget ?? Text(amount, style: amountStyle),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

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
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () => _setExpanded(!isExpanded),
                    child: Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.keyboard_arrow_up_rounded,
                      color: AppColors.primary500,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                if (!isExpanded)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'تفاصيل التسعير',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.arabicBold22.copyWith(
                                color: AppColors.gray950,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'المبلغ الكلي',
                              textAlign: TextAlign.right,
                              style: AppTextStyles.arabicRegular14.copyWith(
                                color: AppColors.gray400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _totalAmount(),
                    ],
                  )
                else ...[
                  Text(
                    'تفاصيل التسعير',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < lineItems.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _priceRow(
                      label: lineItems[i].label,
                      amount: lineItems[i].amountLabel,
                      amountColor: AppColors.primary500,
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.gray200),
                  const SizedBox(height: 12),
                  _priceRow(
                    label: 'المبلغ الكلي',
                    amount: totalLabel,
                    amountColor: AppColors.accent500,
                    isTotal: true,
                    amountWidget: _totalAmount(),
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      style: AppTextStyles.arabicRegular12.copyWith(
                        color: AppColors.gray400,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(
                          text:
                              'السعر لا يشمل الرسوم الإضافية (مثل رسوم عبور الطرق أو مواقف السيارات). يُرجى المحاسبة مع السائق وفقاً ',
                        ),
                        TextSpan(
                          text: 'للتسعيرة العادية',
                          style: AppTextStyles.arabicBold12.copyWith(
                            color: AppColors.primary800,
                            height: 1.5,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
                const SizedBox(height: 20),
                AppButton(
                  text: 'مراجعة الطلب',
                  type: AppButtonType.primary,
                  size: AppButtonSize.large,
                  isExpanded: true,
                  textStyle: AppTextStyles.arabicBold18,
                  onPressed: onReviewPressed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
