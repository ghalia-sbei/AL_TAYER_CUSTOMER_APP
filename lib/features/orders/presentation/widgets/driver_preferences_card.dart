import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum DriverPreferencesCardState { defaultState, noValues }

class DriverPreferencesCard extends StatelessWidget {
  const DriverPreferencesCard({
    super.key,
    this.state = DriverPreferencesCardState.defaultState,
    this.notes,
    this.preferFavoriteDrivers = true,
  });

  final DriverPreferencesCardState state;
  final String? notes;
  final bool preferFavoriteDrivers;

  bool get _hasNotes =>
      state == DriverPreferencesCardState.defaultState &&
      notes != null &&
      notes!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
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
            _NotesRow(hasNotes: _hasNotes, notes: notes),
            const SizedBox(height: 12),
            _PreferredDriversRow(preferFavoriteDrivers: preferFavoriteDrivers),
          ],
        ),
      ),
    );
  }
}

class _NotesRow extends StatelessWidget {
  const _NotesRow({required this.hasNotes, this.notes});

  final bool hasNotes;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              AppAssets.orderDetailsNotesIcon,
              width: 20,
              height: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'ملاحظات للسائق',
              style: AppTextStyles.arabicBold14.copyWith(
                color: AppColors.primary800,
              ),
            ),
            if (!hasNotes) ...[
              const Spacer(),
              Text(
                'لا يوجد',
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.gray400,
                ),
              ),
            ],
          ],
        ),
        if (hasNotes) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                AppAssets.orderDetailsCheckCircleIcon,
                width: 12,
                height: 12,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  notes!,
                  style: AppTextStyles.arabicRegular12.copyWith(
                    color: AppColors.primary600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PreferredDriversRow extends StatelessWidget {
  const _PreferredDriversRow({required this.preferFavoriteDrivers});

  final bool preferFavoriteDrivers;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          AppAssets.orderDetailsPersonsIcon,
          width: 20,
          height: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'السائقين المفضلين أولاً',
            style: AppTextStyles.arabicBold14.copyWith(
              color: AppColors.primary800,
            ),
          ),
        ),
        Text(
          preferFavoriteDrivers ? 'نعم' : 'لا',
          style: AppTextStyles.arabicRegular12.copyWith(
            color: AppColors.primary500,
          ),
        ),
      ],
    );
  }
}
