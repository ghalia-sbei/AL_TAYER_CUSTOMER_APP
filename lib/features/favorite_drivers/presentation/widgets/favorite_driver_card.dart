import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';
import 'package:al_tayer_customer_app/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum DriverAvailability { available, busy, unavailable }

class FavoriteDriverCard extends StatelessWidget {
  const FavoriteDriverCard({
    super.key,
    required this.name,
    required this.vehicleLabel,
    this.imageUrl,
    this.availability = DriverAvailability.available,
    this.onTap,
  });

  final String name;
  final String vehicleLabel;
  final String? imageUrl;
  final DriverAvailability availability;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        UserAvatar(
                          imageUrl: imageUrl,
                          size: 32,
                          borderRadius: 4,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.arabicBold16.copyWith(
                              color: AppColors.gray950,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _AvailabilityBadge(availability: availability),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppAssets.fabVehicleIcon,
                          width: 16,
                          height: 16,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            vehicleLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.arabicRegular12.copyWith(
                              color: AppColors.gray500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const SpecialArrowIcon(color: AppColors.primary500, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.availability});

  final DriverAvailability availability;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (availability) {
      DriverAvailability.available => (
        'متاح',
        AppColors.success50,
        AppColors.success500,
      ),
      DriverAvailability.busy => (
        'مشغول',
        AppColors.accent100,
        AppColors.accent500,
      ),
      DriverAvailability.unavailable => (
        'غير متاح',
        AppColors.gray100,
        AppColors.gray400,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppTextStyles.arabicBold10.copyWith(color: foreground),
      ),
    );
  }
}
