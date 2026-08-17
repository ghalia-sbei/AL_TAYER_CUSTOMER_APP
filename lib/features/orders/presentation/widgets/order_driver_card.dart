import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum OrderDriverCardAction { call, bookmark }

class OrderDriverCard extends StatelessWidget {
  const OrderDriverCard({
    super.key,
    this.name = 'أحمد الهلالي',
    this.vehicleLabel = 'سائق فان سبعة أقدام',
    this.vehicleIconAsset = AppAssets.vehicleSchoolBusIcon,
    this.rating,
    this.imageUrl,
    this.action = OrderDriverCardAction.call,
    this.onCallPressed,
    this.onBookmarkPressed,
  });

  final String name;
  final String vehicleLabel;
  final String vehicleIconAsset;
  final double? rating;
  final String? imageUrl;
  final OrderDriverCardAction action;
  final VoidCallback? onCallPressed;
  final VoidCallback? onBookmarkPressed;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      UserAvatar(
                        imageUrl: imageUrl,
                        size: 32,
                        borderRadius: 4,
                        borderColor: AppColors.accent500,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.arabicBold16.copyWith(
                            color: AppColors.primary800,
                          ),
                        ),
                      ),
                      if (rating != null) ...[
                        const SizedBox(width: 8),
                        _RatingBadge(rating: rating!),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      SvgPicture.asset(vehicleIconAsset, width: 14, height: 14),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          vehicleLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.arabicRegular12.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (action == OrderDriverCardAction.bookmark)
              _BookmarkActionButton(onPressed: onBookmarkPressed)
            else
              AppButton(
                text: 'اتصال',
                type: AppButtonType.primary,
                size: AppButtonSize.medium,
                borderRadius: 6,
                textStyle: AppTextStyles.arabicBold14,
                showIcon: true,
                iconPosition: AppButtonIconPosition.right,
                icon: SvgPicture.asset(
                  AppAssets.orderDetailsPhoneIcon,
                  width: 14,
                  height: 14,
                  colorFilter: const ColorFilter.mode(
                    AppColors.white,
                    BlendMode.srcIn,
                  ),
                ),
                onPressed: onCallPressed,
              ),
          ],
        ),
      ),
    );
  }
}

class _BookmarkActionButton extends StatelessWidget {
  const _BookmarkActionButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.primary600),
          ),
          child: SvgPicture.asset(
            AppAssets.bookmarkIcon,
            width: 14,
            height: 14,
          ),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accent100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.arabicBold10.copyWith(
              color: AppColors.accent500,
            ),
          ),
          const SizedBox(width: 4),
          SvgPicture.asset(AppAssets.fabFilledStarIcon, width: 12, height: 12),
        ],
      ),
    );
  }
}
