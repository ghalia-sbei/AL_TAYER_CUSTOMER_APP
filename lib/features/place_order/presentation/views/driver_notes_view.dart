import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/driver_notes_history_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DriverNotesView extends StatefulWidget {
  const DriverNotesView({super.key});

  @override
  State<DriverNotesView> createState() => _DriverNotesViewState();
}

class _DriverNotesViewState extends State<DriverNotesView> {
  static const _maxLength = 500;

  late final TextEditingController _notesController;
  final _historyNotes = <String>[
    'اتصل بالرقم هاد قبل التحميل\n+963 999 9999 999',
    'اتصل بالرقم هاد قبل التحميل\n+963 999 9999 999',
    'اتصل بالرقم هاد قبل التحميل\n+963 999 9999 999',
  ];

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    _notesController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onNotesChanged(String value) {
    if (value.length <= _maxLength) return;
    _notesController.text = value.substring(0, _maxLength);
    _notesController.selection = TextSelection.collapsed(offset: _maxLength);
  }

  Future<void> _openHistorySheet() async {
    final selected = await DriverNotesHistorySheet.show(
      context,
      notes: _historyNotes,
    );
    if (!mounted || selected == null) return;

    setState(() {
      _notesController.text = selected;
      _notesController.selection = TextSelection.collapsed(
        offset: selected.length,
      );
    });
  }

  void _saveAndConfirm() {
    final note = _notesController.text.trim();
    if (note.isNotEmpty && !_historyNotes.contains(note)) {
      _historyNotes.insert(0, note);
    }
    context.pop(note);
  }

  void _confirm() {
    context.pop(_notesController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final notesLength = _notesController.text.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleIconBack(
          title: 'ملاحظات للسائق',
          leadingAssetPath: AppAssets.appBarSaveIcon,
          leadingColorize: false,
          backgroundColor: AppColors.white,
          onLeadingPressed: _openHistorySheet,
          onBackPressed: () => context.pop(),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            AppTextField(
              controller: _notesController,
              state: AppTextFieldState.enabled,
              showLabel: false,
              showSupportingText: true,
              supportingText: '$notesLength/$_maxLength',
              supportingTextAlign: TextAlign.left,
              hintText: 'هل لديك أي تعليمات خاصة؟',
              minLines: 8,
              maxLines: 10,
              width: double.infinity,
              onChanged: _onNotesChanged,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'حفظ و تأكيد',
              type: AppButtonType.primary,
              size: AppButtonSize.large,
              isExpanded: true,
              textStyle: AppTextStyles.arabicBold18,
              onPressed: _saveAndConfirm,
            ),
            const SizedBox(height: 10),
            AppButton(
              text: 'تأكيد',
              type: AppButtonType.secondary,
              size: AppButtonSize.large,
              isExpanded: true,
              textStyle: AppTextStyles.arabicBold18,
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
