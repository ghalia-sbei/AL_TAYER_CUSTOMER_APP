import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DriverCommentCard extends StatelessWidget {
  const DriverCommentCard({
    super.key,
    required this.userName,
    required this.dateLabel,
    required this.rating,
    this.body,
    this.imageUrl,
    this.tags = const [],
  });

  final String userName;
  final String dateLabel;
  final double rating;
  final String? body;
  final String? imageUrl;
  final List<String> tags;

  bool get _hasBody => body != null && body!.trim().isNotEmpty;
  bool get _hasTags => tags.isNotEmpty;

  String get _ratingLabel {
    if (rating == rating.truncateToDouble()) {
      return rating.toStringAsFixed(0);
    }
    return rating.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              UserAvatar(imageUrl: imageUrl, size: 40, borderRadius: 4),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.arabicBold14.copyWith(
                        color: AppColors.primary950,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateLabel,
                      style: AppTextStyles.arabicRegular10.copyWith(
                        color: AppColors.gray400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _ratingLabel,
                      style: AppTextStyles.arabicBold10.copyWith(
                        color: AppColors.accent500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    SvgPicture.asset(
                      AppAssets.fabFilledStarIcon,
                      width: 10,
                      height: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_hasTags) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.start,
              children: [
                for (final tag in tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary200),
                    ),
                    child: Text(
                      tag,
                      style: AppTextStyles.arabicRegular12.copyWith(
                        color: AppColors.primary600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (_hasBody) ...[
            const SizedBox(height: 12),
            Text(
              body!,
              textAlign: TextAlign.right,
              style: AppTextStyles.arabicRegular12.copyWith(
                color: AppColors.gray700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
