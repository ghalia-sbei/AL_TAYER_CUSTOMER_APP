import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DriverRatingBreakdown {
  const DriverRatingBreakdown({required this.stars, required this.percent});

  final int stars;
  final int percent;
}

class DriverRatingContainer extends StatelessWidget {
  const DriverRatingContainer({
    super.key,
    required this.name,
    required this.licenseTag,
    required this.rating,
    required this.maxRating,
    required this.ordersCount,
    required this.vehicleLabel,
    required this.breakdown,
    this.imageUrl,
  });

  final String name;
  final String licenseTag;
  final double rating;
  final int maxRating;
  final int ordersCount;
  final String vehicleLabel;
  final List<DriverRatingBreakdown> breakdown;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final filledStars = rating.floor().clamp(0, maxRating);
    final sortedBreakdown = [...breakdown]
      ..sort((a, b) => b.stars.compareTo(a.stars));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          UserAvatar(imageUrl: imageUrl, size: 96, borderRadius: 16),
          const SizedBox(height: 2),
          Text(
            name,
            textAlign: TextAlign.center,
            style: AppTextStyles.arabicBold16.copyWith(
              color: AppColors.gray950,
            ),
          ),
          if (licenseTag.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accent50,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                licenseTag,
                style: AppTextStyles.arabicBold10.copyWith(
                  color: AppColors.accent500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.ltr,
                children: [
                  Text(
                    '${rating.toStringAsFixed(rating.truncateToDouble() == rating ? 0 : 1)} من $maxRating',
                    style: AppTextStyles.arabicRegular12.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(maxRating, (index) {
                      final isFilled = index < filledStars;
                      return Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: SvgPicture.asset(
                          isFilled
                              ? AppAssets.fabFilledStarIcon
                              : AppAssets.fabStarIcon,
                          width: 18,
                          height: 18,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$ordersCount طلب',
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.gray600,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.primary500,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Text(
                vehicleLabel,
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.gray600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...sortedBreakdown.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _RatingBarRow(stars: item.stars, percent: item.percent),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingBarRow extends StatelessWidget {
  const _RatingBarRow({required this.stars, required this.percent});

  final int stars;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final fraction = (percent.clamp(0, 100)) / 100;

    return Row(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$stars',
              style: AppTextStyles.arabicRegular12.copyWith(
                color: AppColors.gray950,
              ),
            ),
            const SizedBox(width: 2),
            SvgPicture.asset(
              AppAssets.fabFilledStarIcon,
              width: 12,
              height: 12,
            ),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 8,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: fraction <= 0
                  ? const SizedBox.shrink()
                  : FractionallySizedBox(
                      widthFactor: fraction,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.primary500,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text(
            '$percent%',
            textAlign: TextAlign.left,
            style: AppTextStyles.arabicRegular12.copyWith(
              color: AppColors.gray950,
            ),
          ),
        ),
      ],
    );
  }
}
