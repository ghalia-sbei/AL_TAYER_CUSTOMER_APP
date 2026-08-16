import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_radio_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/cancellation_reason_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/add_tip_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum _CancelWhyOption { noLongerNeed, changeDetails }

class CancelOrderDialogs {
  CancelOrderDialogs._();

  static Future<void> show(
    BuildContext context, {
    ValueChanged<int>? onCanceled,
    bool offerUpgrade = false,
    int? orderId,
    int? orderTotal,
  }) async {
    final reasonsResult =
        await getIt<OrdersRepository>().getCancellationReasons();
    if (!context.mounted) return;

    final reasons = reasonsResult.fold<CancellationReasonsGroupedModel?>(
      (failure) {
        AppSnackbar.show(
          context,
          text: failure.message,
          type: AppSnackbarType.error,
        );
        return null;
      },
      (data) => data,
    );
    if (reasons == null || !context.mounted) return;

    if (offerUpgrade) {
      return _showUpgradeChance(
        context,
        reasons: reasons,
        onCanceled: onCanceled,
        orderId: orderId,
        orderTotal: orderTotal,
      );
    }
    return _showConfirm(
      context,
      reasons: reasons,
      onCanceled: onCanceled,
    );
  }

  static Future<void> _showUpgradeChance(
    BuildContext context, {
    required CancellationReasonsGroupedModel reasons,
    ValueChanged<int>? onCanceled,
    int? orderId,
    int? orderTotal,
  }) {
    return CustomDialog.show(
      context: context,
      title: 'لسا في فرصة!',
      subtitle: 'قبل ما تلغي، فيك ترقي طلبك لزيادة فرص العثور على سائق.',
      textAlign: TextAlign.right,
      primaryButtonText: 'ترقية الطلب',
      secondaryButtonText: 'متابعة للإلغاء',
      secondaryForegroundColor: AppColors.error500,
      secondaryBorderColor: AppColors.error500,
      onPrimaryPressed: () => AddTipDialog.show(
        context,
        orderTotal: orderTotal ?? AddTipDialog.orderBaseTotal,
        onBack: () => _showUpgradeChance(
          context,
          reasons: reasons,
          onCanceled: onCanceled,
          orderId: orderId,
          orderTotal: orderTotal,
        ),
        onConfirmed: (amount) async {
          if (orderId == null) return;
          final result = await getIt<OrdersRepository>().addTip(
            orderId,
            amount: amount,
          );
          if (!context.mounted) return;
          result.fold(
            (failure) => AppSnackbar.show(
              context,
              text: failure.message,
              type: AppSnackbarType.error,
            ),
            (message) => AppSnackbar.show(
              context,
              text: message,
              type: AppSnackbarType.success,
            ),
          );
        },
      ),
      onSecondaryPressed: () => _showWhyCancel(
        context,
        reasons: reasons,
        onCanceled: onCanceled,
        onBack: () => _showUpgradeChance(
          context,
          reasons: reasons,
          onCanceled: onCanceled,
          orderId: orderId,
          orderTotal: orderTotal,
        ),
      ),
    );
  }

  static Future<void> _showConfirm(
    BuildContext context, {
    required CancellationReasonsGroupedModel reasons,
    ValueChanged<int>? onCanceled,
  }) {
    return CustomDialog.show(
      context: context,
      title: 'بدّك تلغي الطلب؟',
      subtitle:
          'طلبك لسا قيد البحث عن سائق. إذا كنت متأكد، فيك تلغيه بكل سهولة.',
      textAlign: TextAlign.right,
      primaryButtonText: 'متابعة الطلب',
      secondaryButtonText: 'متابعة الإلغاء',
      secondaryForegroundColor: AppColors.error500,
      secondaryBorderColor: AppColors.error500,
      onSecondaryPressed: () => _showWhyCancel(
        context,
        reasons: reasons,
        onCanceled: onCanceled,
      ),
    );
  }

  static Future<void> _showWhyCancel(
    BuildContext context, {
    required CancellationReasonsGroupedModel reasons,
    ValueChanged<int>? onCanceled,
    VoidCallback? onBack,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _WhyCancelDialog(
        parentContext: context,
        onCanceled: onCanceled,
        onBack: onBack ??
            () => _showConfirm(
                  context,
                  reasons: reasons,
                  onCanceled: onCanceled,
                ),
        onContinue: (option) {
          final list = option == _CancelWhyOption.noLongerNeed
              ? reasons.noLongerNeedService
              : reasons.modifyOrder;
          _showReason(
            context,
            reasons: list,
            grouped: reasons,
            onCanceled: onCanceled,
          );
        },
      ),
    );
  }

  static Future<void> _showReason(
    BuildContext context, {
    required List<CancellationReasonModel> reasons,
    required CancellationReasonsGroupedModel grouped,
    ValueChanged<int>? onCanceled,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _CancelReasonDialog(
        parentContext: context,
        reasons: reasons,
        onCanceled: onCanceled,
        onBack: () => _showWhyCancel(
          context,
          reasons: grouped,
          onCanceled: onCanceled,
        ),
        onConfirm: (reasonId) => onCanceled?.call(reasonId),
      ),
    );
  }
}

class _WhyCancelDialog extends StatefulWidget {
  const _WhyCancelDialog({
    required this.parentContext,
    required this.onBack,
    required this.onContinue,
    this.onCanceled,
  });

  final BuildContext parentContext;
  final ValueChanged<int>? onCanceled;
  final VoidCallback onBack;
  final ValueChanged<_CancelWhyOption> onContinue;

  @override
  State<_WhyCancelDialog> createState() => _WhyCancelDialogState();
}

class _WhyCancelDialogState extends State<_WhyCancelDialog> {
  _CancelWhyOption? _selected;

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'ليش بدك تلغي الطلب؟',
      textAlign: TextAlign.right,
      contentSpacing: 16,
      content: Column(
        children: [
          _ChevronOptionTile(
            label: 'لم أعد احتاج الخدمة حالياً',
            isSelected: _selected == _CancelWhyOption.noLongerNeed,
            onTap: () =>
                setState(() => _selected = _CancelWhyOption.noLongerNeed),
          ),
          const SizedBox(height: 8),
          _ChevronOptionTile(
            label: 'أحتاج الى تغيير تفاصيل الطلب',
            isSelected: _selected == _CancelWhyOption.changeDetails,
            onTap: () =>
                setState(() => _selected = _CancelWhyOption.changeDetails),
          ),
        ],
      ),
      primaryButtonText: 'كمّل',
      secondaryButtonText: 'عودة',
      onPrimaryPressed: () {
        final selected = _selected;
        if (selected == null) return;
        widget.onContinue(selected);
      },
      onSecondaryPressed: widget.onBack,
    );
  }
}

class _CancelReasonDialog extends StatefulWidget {
  const _CancelReasonDialog({
    required this.parentContext,
    required this.reasons,
    required this.onBack,
    required this.onConfirm,
    this.onCanceled,
  });

  final BuildContext parentContext;
  final List<CancellationReasonModel> reasons;
  final ValueChanged<int>? onCanceled;
  final VoidCallback onBack;
  final ValueChanged<int> onConfirm;

  @override
  State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
}

class _CancelReasonDialogState extends State<_CancelReasonDialog> {
  int? _selectedId;

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'شو السبب؟',
      textAlign: TextAlign.right,
      contentSpacing: 16,
      content: Column(
        children: [
          for (var i = 0; i < widget.reasons.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _RadioOptionTile(
              label: widget.reasons[i].name,
              value: widget.reasons[i].id,
              groupValue: _selectedId,
              onChanged: (value) => setState(() => _selectedId = value),
            ),
          ],
        ],
      ),
      primaryButtonText: 'تأكيد',
      secondaryButtonText: 'عودة',
      onPrimaryPressed: () {
        final selected = _selectedId;
        if (selected == null) return;
        widget.onConfirm(selected);
      },
      onSecondaryPressed: widget.onBack,
    );
  }
}

class _ChevronOptionTile extends StatelessWidget {
  const _ChevronOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gray50,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary500 : AppColors.gray200,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular16.copyWith(
                    color: AppColors.primary800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SvgPicture.asset(AppAssets.leftArrowIcon, width: 16, height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioOptionTile extends StatelessWidget {
  const _RadioOptionTile({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int? groupValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return Material(
      color: AppColors.gray50,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary500 : AppColors.gray200,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular16.copyWith(
                    color: AppColors.primary800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AppRadioButton<int>(
                value: value,
                groupValue: groupValue ?? -1,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
