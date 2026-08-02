import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

enum OrderDetailsBottomBarVariant { active, completed, cancelled }

class OrderDetailsBottomBar extends StatelessWidget {
  const OrderDetailsBottomBar({
    super.key,
    this.variant = OrderDetailsBottomBarVariant.active,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final OrderDetailsBottomBarVariant variant;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  static const double _topRadius = 32;

  bool get _isSingleButton =>
      variant == OrderDetailsBottomBarVariant.cancelled;

  String get _primaryLabel => switch (variant) {
        OrderDetailsBottomBarVariant.active => 'تتبع الطلب',
        OrderDetailsBottomBarVariant.completed => 'قيم السائق',
        OrderDetailsBottomBarVariant.cancelled => 'إعادة الطلب',
      };

  String get _secondaryLabel => switch (variant) {
        OrderDetailsBottomBarVariant.active => 'تعديل الطلب',
        OrderDetailsBottomBarVariant.completed => 'إعادة الطلب',
        OrderDetailsBottomBarVariant.cancelled => '',
      };

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(_topRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + bottomInset),
        child: _isSingleButton
            ? AppButton(
                text: _primaryLabel,
                type: AppButtonType.primary,
                size: AppButtonSize.large,
                isExpanded: true,
                textStyle: AppTextStyles.arabicBold18,
                onPressed: onPrimaryPressed,
              )
            : Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: _primaryLabel,
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: onPrimaryPressed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: _secondaryLabel,
                      type: AppButtonType.secondary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: onSecondaryPressed,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
