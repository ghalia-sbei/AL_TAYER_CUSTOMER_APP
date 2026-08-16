import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum NotificationCardType { notification, promotion }

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.dateLabel,
    this.isRead = true,
    this.discountRateLabel,
    this.discountCode,
    this.onCopyCode,
    this.onTap,
  });

  final NotificationCardType type;
  final String title;
  final String subtitle;
  final String dateLabel;
  final bool isRead;
  final String? discountRateLabel;
  final String? discountCode;
  final VoidCallback? onCopyCode;
  final VoidCallback? onTap;

  bool get _isPromotion => type == NotificationCardType.promotion;
  bool get _isUnread => !isRead;

  String get _iconAsset => _isPromotion
      ? AppAssets.notificationCardPromotionIcon
      : AppAssets.notificationCardNotificationIcon;

  Color get _cardColor =>
      _isUnread ? AppColors.primary50 : AppColors.gray50;

  Color get _titleColor =>
      _isUnread ? AppColors.gray950 : AppColors.gray700;

  Color get _bodyColor =>
      _isUnread ? AppColors.gray700 : AppColors.gray500;

  Color get _dateColor =>
      _isUnread ? AppColors.accent500 : AppColors.gray400;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _cardColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isUnread ? AppColors.primary200 : AppColors.gray200,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: _isPromotion ? _buildPromotion() : _buildNotification(),
          ),
        ),
      ),
    );
  }

  Widget _buildUnreadDot() {
    if (!_isUnread) return const SizedBox.shrink();
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsetsDirectional.only(start: 6, top: 4),
      decoration: const BoxDecoration(
        color: AppColors.primary500,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildNotification() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: SvgPicture.asset(_iconAsset, width: 24, height: 24),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: (_isUnread
                                    ? AppTextStyles.arabicBold14
                                    : AppTextStyles.arabicRegular14)
                                .copyWith(color: _titleColor),
                          ),
                        ),
                        _buildUnreadDot(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dateLabel,
                    style: AppTextStyles.arabicRegular10.copyWith(
                      color: _dateColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTextStyles.arabicRegular10.copyWith(
                  color: _bodyColor,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPromotion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: SvgPicture.asset(_iconAsset, width: 24, height: 24),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: (_isUnread
                                  ? AppTextStyles.arabicBold14
                                  : AppTextStyles.arabicRegular14)
                              .copyWith(color: _titleColor),
                        ),
                      ),
                      _buildUnreadDot(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.arabicRegular10.copyWith(
                      color: _bodyColor,
                      height: 1.4,
                    ),
                  ),
                  if (discountRateLabel != null || dateLabel.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (discountRateLabel != null)
                          Expanded(
                            child: Text(
                              discountRateLabel!,
                              textAlign: TextAlign.start,
                              style: AppTextStyles.arabicRegular10.copyWith(
                                color: _dateColor,
                              ),
                            ),
                          )
                        else
                          const Spacer(),
                        if (dateLabel.isNotEmpty)
                          Text(
                            dateLabel,
                            style: AppTextStyles.arabicRegular10.copyWith(
                              color: _dateColor,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (discountCode != null && onCopyCode != null) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'كود الخصم: $discountCode',
                  style: AppTextStyles.arabicBold12.copyWith(
                    color: _isUnread
                        ? AppColors.primary500
                        : AppColors.primary400,
                  ),
                ),
              ),
              AppButton(
                text: 'نسخ الكود',
                textStyle: AppTextStyles.arabicBold14,
                type: AppButtonType.secondary,
                size: AppButtonSize.small,
                showIcon: true,
                iconPosition: AppButtonIconPosition.left,
                icon: SvgPicture.asset(
                  AppAssets.copyIcon,
                  width: 10,
                  height: 10,
                ),
                onPressed: onCopyCode,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
