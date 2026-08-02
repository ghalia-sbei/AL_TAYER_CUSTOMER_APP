import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum MyLocationCardState { disabled, loading, enabled }

class MyLocationCard extends StatelessWidget {
  const MyLocationCard({
    super.key,
    this.state = MyLocationCardState.disabled,
    this.address,
    this.onTap,
  });

  final MyLocationCardState state;
  final String? address;
  final VoidCallback? onTap;

  static const double _radius = 12;
  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    final config = switch (state) {
      MyLocationCardState.disabled => (
        icon: AppAssets.locationCardDisabledIcon,
        title: 'خدمة الموقع متوقفة',
        subtitle: 'اضغط هنا لتفعيل الخدمة',
        badgeLabel: 'متوقفة',
        badgeBackground: AppColors.warning50,
        badgeForeground: AppColors.warning500,
      ),
      MyLocationCardState.loading => (
        icon: AppAssets.locationCardLoadingIcon,
        title: 'خدمة الموقع',
        subtitle: 'جار تحميل الموقع...',
        badgeLabel: null,
        badgeBackground: AppColors.transparent,
        badgeForeground: AppColors.transparent,
      ),
      MyLocationCardState.enabled => (
        icon: AppAssets.locationCardEnabledIcon,
        title: 'موقعي',
        subtitle: address ?? '',
        badgeLabel: 'فعّالة',
        badgeBackground: AppColors.success50,
        badgeForeground: AppColors.success500,
      ),
    };

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          onTap: state == MyLocationCardState.loading ? null : onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            config.icon,
                            width: _iconSize,
                            height: _iconSize,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              config.title,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.arabicBold16.copyWith(
                                color: AppColors.primary800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (config.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          config.subtitle,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.arabicRegular12.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (config.badgeLabel != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: config.badgeBackground,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      config.badgeLabel!,
                      style: AppTextStyles.arabicBold10.copyWith(
                        color: config.badgeForeground,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
