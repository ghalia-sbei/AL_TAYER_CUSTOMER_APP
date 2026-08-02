import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

class DriverNotesHistorySheet extends StatelessWidget {
  const DriverNotesHistorySheet({
    super.key,
    required this.notes,
    required this.onSelected,
  });

  final List<String> notes;
  final ValueChanged<String> onSelected;

  static Future<String?> show(
    BuildContext context, {
    required List<String> notes,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DriverNotesHistorySheet(
          notes: notes,
          onSelected: (note) => Navigator.of(context).pop(note),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'سجل الملاحظات',
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 16),
              if (notes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'لا توجد ملاحظات محفوظة',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.arabicRegular14.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: notes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return _HistoryNoteTile(
                        note: note,
                        onTap: () => onSelected(note),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryNoteTile extends StatelessWidget {
  const _HistoryNoteTile({required this.note, required this.onTap});

  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lines = note
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gray200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < lines.length; i++) ...[
                if (i > 0) const SizedBox(height: 2),
                Text(
                  lines[i],
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: AppColors.primary500,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
