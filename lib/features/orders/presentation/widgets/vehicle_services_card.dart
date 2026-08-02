import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum VehicleServicesCardState { defaultState, noValues }

class VehicleServicesCard extends StatelessWidget {
  const VehicleServicesCard({
    super.key,
    this.state = VehicleServicesCardState.defaultState,
    this.vehicleLabel = 'فان',
    this.vehicleIconAsset = AppAssets.vehicleSchoolBusIcon,
    this.dimensionsLabel = '1.5 * 1.5 * 2.8 متر',
    this.weightLabel = 'حد أقصى 1000 كغ',
    this.services = const ['حقيبة حرارية'],
  });

  final VehicleServicesCardState state;
  final String vehicleLabel;
  final String vehicleIconAsset;
  final String dimensionsLabel;
  final String weightLabel;
  final List<String> services;

  @override
  Widget build(BuildContext context) {
    final hasServices =
        state == VehicleServicesCardState.defaultState && services.isNotEmpty;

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
            Row(
              children: [
                SvgPicture.asset(vehicleIconAsset, width: 24, height: 24),
                const SizedBox(width: 4),
                Text(
                  vehicleLabel,
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.primary800,
                  ),
                ),
                const Spacer(),
                SvgPicture.asset(
                  AppAssets.vehicleVolumeIcon,
                  width: 12,
                  height: 12,
                ),
                const SizedBox(width: 4),
                Text(
                  dimensionsLabel,
                  style: AppTextStyles.arabicRegular10.copyWith(
                    color: AppColors.accent500,
                  ),
                ),
                const SizedBox(width: 12),
                SvgPicture.asset(
                  AppAssets.vehicleWeightIcon,
                  width: 12,
                  height: 12,
                ),
                const SizedBox(width: 4),
                Text(
                  weightLabel,
                  style: AppTextStyles.arabicRegular10.copyWith(
                    color: AppColors.accent500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (hasServices)
              ...services.map(
                (service) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.orderDetailsCheckCircleIcon,
                        width: 12,
                        height: 12,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        service,
                        style: AppTextStyles.arabicRegular12.copyWith(
                          color: AppColors.primary600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Text(
                'لا يوجد خدمات إضافية.',
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.gray400,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
