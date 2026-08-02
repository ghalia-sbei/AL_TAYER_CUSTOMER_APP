import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_checkbox.dart';
import 'package:al_tayer_customer_app/core/widgets/app_radio_button.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/add_tip_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum _CancelWhyOption { noLongerNeed, changeDetails }

enum _CancelChangeOption {
  points,
  driverNotes,
  additionalServices,
  itemDetails,
  other,
}

enum _CancelReasonOption {
  foundOtherService,
  waitedTooLong,
  noLongerNeedDelivery,
  orderedByMistake,
  couldNotFindDriver,
}

class CancelOrderDialogs {
  CancelOrderDialogs._();

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onCanceled,
    bool offerUpgrade = false,
  }) {
    if (offerUpgrade) {
      return _showUpgradeChance(context, onCanceled: onCanceled);
    }
    return _showConfirm(context, onCanceled: onCanceled);
  }

  static Future<void> _showUpgradeChance(
    BuildContext context, {
    VoidCallback? onCanceled,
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
        onBack: () => _showUpgradeChance(context, onCanceled: onCanceled),
        onConfirmed: (_) {
          // Tip API will be wired later.
        },
      ),
      onSecondaryPressed: () => _showWhyCancel(
        context,
        onCanceled: onCanceled,
        onBack: () => _showUpgradeChance(context, onCanceled: onCanceled),
      ),
    );
  }

  static Future<void> _showConfirm(
    BuildContext context, {
    VoidCallback? onCanceled,
  }) {
    return CustomDialog.show(
      context: context,
      title: 'بدّك تلغي الطلب؟',
      subtitle:
          'طلبك لسا قيد المراجعة وما بلشنا بتنفيذه. إذا كنت متأكد، فيك تلغيه بكل سهولة.',
      textAlign: TextAlign.right,
      primaryButtonText: 'متابعة الطلب',
      secondaryButtonText: 'متابعة الإلغاء',
      secondaryForegroundColor: AppColors.error500,
      secondaryBorderColor: AppColors.error500,
      onSecondaryPressed: () => _showWhyCancel(context, onCanceled: onCanceled),
    );
  }

  static Future<void> _showWhyCancel(
    BuildContext context, {
    VoidCallback? onCanceled,
    VoidCallback? onBack,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _WhyCancelDialog(
        parentContext: context,
        onCanceled: onCanceled,
        onBack: onBack ?? () => _showConfirm(context, onCanceled: onCanceled),
        onContinue: (option) {
          switch (option) {
            case _CancelWhyOption.noLongerNeed:
              _showReason(context, onCanceled: onCanceled);
            case _CancelWhyOption.changeDetails:
              _showWhatToChange(context, onCanceled: onCanceled);
          }
        },
      ),
    );
  }

  static Future<void> _showWhatToChange(
    BuildContext context, {
    VoidCallback? onCanceled,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _WhatToChangeDialog(
        parentContext: context,
        onCanceled: onCanceled,
        onBack: () => _showWhyCancel(context, onCanceled: onCanceled),
        onConfirm: (_) => onCanceled?.call(),
      ),
    );
  }

  static Future<void> _showReason(
    BuildContext context, {
    VoidCallback? onCanceled,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _CancelReasonDialog(
        parentContext: context,
        onCanceled: onCanceled,
        onBack: () => _showWhyCancel(context, onCanceled: onCanceled),
        onConfirm: (_) => onCanceled?.call(),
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
  final VoidCallback? onCanceled;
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
        if (selected == null) {
          CancelOrderDialogs._showWhyCancel(
            widget.parentContext,
            onCanceled: widget.onCanceled,
          );
          return;
        }
        widget.onContinue(selected);
      },
      onSecondaryPressed: widget.onBack,
    );
  }
}

class _WhatToChangeDialog extends StatefulWidget {
  const _WhatToChangeDialog({
    required this.parentContext,
    required this.onBack,
    required this.onConfirm,
    this.onCanceled,
  });

  final BuildContext parentContext;
  final VoidCallback? onCanceled;
  final VoidCallback onBack;
  final ValueChanged<Set<_CancelChangeOption>> onConfirm;

  @override
  State<_WhatToChangeDialog> createState() => _WhatToChangeDialogState();
}

class _WhatToChangeDialogState extends State<_WhatToChangeDialog> {
  final _selected = <_CancelChangeOption>{};

  static const _options = [
    (_CancelChangeOption.points, 'نقاط التعبئة أو التوقف'),
    (_CancelChangeOption.driverNotes, 'ملاحظات السائق'),
    (_CancelChangeOption.additionalServices, 'الخدمات الإضافية'),
    (_CancelChangeOption.itemDetails, 'تفاصيل العناصر'),
    (_CancelChangeOption.other, 'أخرى'),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'شو بدك تغيّر؟',
      subtitle: 'فيك تختار أكثر من خيار',
      textAlign: TextAlign.right,
      contentSpacing: 16,
      content: Column(
        children: [
          for (var i = 0; i < _options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _CheckboxOptionTile(
              label: _options[i].$2,
              value: _selected.contains(_options[i].$1),
              onChanged: (checked) {
                setState(() {
                  if (checked) {
                    _selected.add(_options[i].$1);
                  } else {
                    _selected.remove(_options[i].$1);
                  }
                });
              },
            ),
          ],
        ],
      ),
      primaryButtonText: 'تأكيد',
      secondaryButtonText: 'عودة',
      onPrimaryPressed: () {
        if (_selected.isEmpty) {
          CancelOrderDialogs._showWhatToChange(
            widget.parentContext,
            onCanceled: widget.onCanceled,
          );
          return;
        }
        widget.onConfirm(Set<_CancelChangeOption>.from(_selected));
      },
      onSecondaryPressed: widget.onBack,
    );
  }
}

class _CancelReasonDialog extends StatefulWidget {
  const _CancelReasonDialog({
    required this.parentContext,
    required this.onBack,
    required this.onConfirm,
    this.onCanceled,
  });

  final BuildContext parentContext;
  final VoidCallback? onCanceled;
  final VoidCallback onBack;
  final ValueChanged<_CancelReasonOption> onConfirm;

  @override
  State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
}

class _CancelReasonDialogState extends State<_CancelReasonDialog> {
  _CancelReasonOption? _selected;

  static const _options = [
    (_CancelReasonOption.foundOtherService, 'وجدت خدمة أخرى'),
    (_CancelReasonOption.waitedTooLong, 'انتظرت لوقت طويل'),
    (_CancelReasonOption.noLongerNeedDelivery, 'لم أعد احتاج لتوصيل البضائع'),
    (_CancelReasonOption.orderedByMistake, 'قمت بالطلب عن طريق الخطأ'),
    (_CancelReasonOption.couldNotFindDriver, 'لم أستطع إيجاد سائق لطلبي'),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'شو السبب؟',
      textAlign: TextAlign.right,
      contentSpacing: 16,
      content: Column(
        children: [
          for (var i = 0; i < _options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _RadioOptionTile(
              label: _options[i].$2,
              value: _options[i].$1,
              groupValue: _selected,
              onChanged: (value) => setState(() => _selected = value),
            ),
          ],
        ],
      ),
      primaryButtonText: 'تأكيد',
      secondaryButtonText: 'عودة',
      onPrimaryPressed: () {
        final selected = _selected;
        if (selected == null) {
          CancelOrderDialogs._showReason(
            widget.parentContext,
            onCanceled: widget.onCanceled,
          );
          return;
        }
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

class _CheckboxOptionTile extends StatelessWidget {
  const _CheckboxOptionTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gray50,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value ? AppColors.primary500 : AppColors.gray200,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular16.copyWith(
                    color: AppColors.gray950,
                  ),
                ),
              ),
              AppCheckbox(
                value: value,
                onChanged: onChanged,
                size: 18,
                hitExtent: 28,
              ),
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
  final _CancelReasonOption value;
  final _CancelReasonOption? groupValue;
  final ValueChanged<_CancelReasonOption> onChanged;

  bool get _isSelected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gray50,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isSelected ? AppColors.primary500 : AppColors.gray200,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular16.copyWith(
                    color: AppColors.gray950,
                  ),
                ),
              ),
              AppRadioButton<_CancelReasonOption?>(
                value: value,
                groupValue: groupValue,
                onChanged: (selected) {
                  if (selected != null) onChanged(selected);
                },
                size: 18,
                hitExtent: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
