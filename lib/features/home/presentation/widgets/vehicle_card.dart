import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum VehicleCardState { defaultState, selected }

class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.title,
    required this.iconAsset,
    this.description = 'الوصف',
    this.volumeLabel = 'الحجم',
    this.weightLabel = 'الوزن',
    this.state = VehicleCardState.defaultState,
    this.onTap,
  });

  final String title;
  final String description;
  final String volumeLabel;
  final String weightLabel;
  final String iconAsset;
  final VehicleCardState state;
  final VoidCallback? onTap;

  static const double _radius = 12;
  static const double _defaultHeight = 64;

  bool get _isSelected => state == VehicleCardState.selected;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_radius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          height: _isSelected ? null : _defaultHeight,
          decoration: BoxDecoration(
            color: AppColors.gray50,
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(
              color: _isSelected ? AppColors.primary500 : AppColors.transparent,
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: _isSelected ? _buildSelectedContent() : _buildDefaultContent(),
        ),
      ),
    );
  }

  Widget _buildDefaultContent() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(iconAsset, width: 28, height: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicBold14.copyWith(
              color: AppColors.gray950,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(iconAsset, width: 28, height: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicBold14.copyWith(
                  color: AppColors.gray950,
                ),
              ),
            ),
            const SizedBox(width: 10),
            SvgPicture.asset(
              AppAssets.vehicleSelectedIcon,
              width: 22,
              height: 22,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          description,
          textAlign: TextAlign.right,
          style: AppTextStyles.arabicRegular10.copyWith(
            color: AppColors.gray400,
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SpecItem(
                label: volumeLabel,
                iconAsset: AppAssets.vehicleVolumeIcon,
              ),
              const SizedBox(width: 24),
              _SpecItem(
                label: weightLabel,
                iconAsset: AppAssets.vehicleWeightIcon,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecItem extends StatelessWidget {
  const _SpecItem({required this.label, required this.iconAsset});

  final String label;
  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          iconAsset,
          width: 14,
          height: 14,
          colorFilter: const ColorFilter.mode(
            AppColors.accent500,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTextStyles.arabicRegular10.copyWith(
            color: AppColors.accent500,
          ),
        ),
      ],
    );
  }
}
