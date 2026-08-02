import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum LocationCardState { defaultState, saved }

class LocationCard extends StatelessWidget {
  const LocationCard({
    super.key,
    required this.title,
    this.subtitle,
    this.state = LocationCardState.saved,
    this.showCaption = false,
    this.showArrow = false,
    this.showActions = true,
    this.iconAsset = AppAssets.locationCardBookmarkFilledIcon,
    this.captionText = 'افتراضي',
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onArrowTap,
    this.arrowIconAsset = AppAssets.locationCardReplyIcon,
  });

  final String title;
  final String? subtitle;
  final LocationCardState state;
  final bool showCaption;
  final bool showArrow;
  final bool showActions;
  final String iconAsset;
  final String arrowIconAsset;
  final String captionText;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onArrowTap;

  static const double _radius = 12;
  static const double _leadingIconSize = 20;
  static const double _actionIconSize = 16;

  bool get _hasSubtitle => subtitle != null && subtitle!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(_radius),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(_radius),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(12, showCaption ? 18 : 12, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                iconAsset,
                                width: _leadingIconSize,
                                height: _leadingIconSize,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  title,
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.arabicBold14.copyWith(
                                    color: AppColors.gray950,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_hasSubtitle) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitle!,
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
                    if (showActions || showArrow) ...[
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (showActions) ...[
                            _ActionIconButton(
                              iconAsset: AppAssets.locationCardPenIcon,
                              onTap: onEdit,
                            ),
                            const SizedBox(width: 4),
                            _ActionIconButton(
                              iconAsset: AppAssets.locationCardTrashIcon,
                              onTap: onDelete,
                            ),
                          ],
                          if (showArrow) ...[
                            if (showActions) const SizedBox(width: 4),
                            _ActionIconButton(
                              iconAsset: arrowIconAsset,
                              onTap: onArrowTap ?? onTap,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (showCaption)
            Positioned(
              top: -10,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary500,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    captionText,
                    style: AppTextStyles.arabicBold10.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({required this.iconAsset, this.onTap});

  final String iconAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SvgPicture.asset(
          iconAsset,
          width: LocationCard._actionIconSize,
          height: LocationCard._actionIconSize,
        ),
      ),
    );
  }
}
