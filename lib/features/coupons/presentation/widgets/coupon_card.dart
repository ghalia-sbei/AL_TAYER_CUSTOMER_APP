import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/responses/coupon_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CouponCard extends StatelessWidget {
  const CouponCard({
    super.key,
    required this.code,
    required this.discountType,
    required this.discountDisplay,
    required this.discountUnitLabel,
    required this.expiryDateLabel,
    this.isExpired = false,
    this.showButton = false,
    this.onApplyPressed,
  });

  final String code;
  final CouponDiscountType discountType;
  final String discountDisplay;
  final String discountUnitLabel;
  final String expiryDateLabel;
  final bool isExpired;
  final bool showButton;
  final VoidCallback? onApplyPressed;

  static const double _discountWidth = 90;
  static const double _notchRadius = 10;
  static const double _cardRadius = 16;
  static const double _cardHeight = 100;
  static const double _expiredCardHeight = 100;

  bool get _isFixed => discountType == CouponDiscountType.fixed;

  double get _height => isExpired ? _expiredCardHeight : _cardHeight;

  Color get _themeColor {
    if (isExpired) return AppColors.gray300;
    if (_isFixed) return AppColors.accent500;
    return AppColors.primary500;
  }

  Color get _pressedColor {
    if (_isFixed) return AppColors.accent600;
    return AppColors.primary600;
  }

  String get _dateText {
    if (isExpired) {
      if (expiryDateLabel.isEmpty) return 'منتهي الصلاحية';
      return 'انتهت صلاحيته بتاريخ $expiryDateLabel';
    }
    if (expiryDateLabel.isEmpty) return 'صالح بدون تاريخ انتهاء';
    return 'صالح لغاية $expiryDateLabel';
  }

  @override
  Widget build(BuildContext context) {
    final theme = _themeColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
      child: SizedBox(
        height: _height,
        child: Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.gray50,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(_cardRadius),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    14,
                    isExpired ? 10 : 12,
                    14,
                    isExpired ? 10 : 12,
                  ),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'كود الكوبون',
                                    textAlign: TextAlign.right,
                                    style: AppTextStyles.arabicRegular12
                                        .copyWith(color: AppColors.gray400),
                                  ),
                                  Text(
                                    code,
                                    textAlign: TextAlign.right,
                                    style: AppTextStyles.arabicBold16.copyWith(
                                      color: AppColors.gray950,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SvgPicture.asset(
                              AppAssets.couponCardCouponIcon,
                              width: 16,
                              height: 16,
                              colorFilter: ColorFilter.mode(
                                theme,
                                BlendMode.srcIn,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            SvgPicture.asset(
                              AppAssets.couponCardTimeIcon,
                              width: 12,
                              height: 12,
                              colorFilter: ColorFilter.mode(
                                theme,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _dateText,
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.arabicRegular10.copyWith(
                                  color: theme,
                                ),
                              ),
                            ),
                            if (showButton) ...[
                              const SizedBox(width: 8),
                              AppButton(
                                text: 'تطبيق',
                                type: AppButtonType.primary,
                                size: AppButtonSize.small,
                                horizontalPadding: 18,
                                borderRadius: 6,
                                backgroundColor: theme,
                                pressedBackgroundColor: _pressedColor,
                                textStyle: AppTextStyles.arabicBold14.copyWith(
                                  color: AppColors.white,
                                ),
                                onPressed: isExpired ? null : onApplyPressed,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ClipPath(
              clipper: const _DiscountNotchClipper(
                notchRadius: _notchRadius,
                cardRadius: _cardRadius,
              ),
              child: SizedBox(
                width: _discountWidth,
                height: _height,
                child: ColoredBox(
                  color: theme,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        discountDisplay,
                        style: AppTextStyles.arabicBold28.copyWith(
                          color: AppColors.gray50,
                          fontSize: discountDisplay.length > 5
                              ? (isExpired ? 18 : 20)
                              : (isExpired ? 24 : 28),
                        ),
                      ),
                      Text(
                        discountUnitLabel,
                        style: AppTextStyles.arabicBold12.copyWith(
                          color: AppColors.gray50,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cuts a semicircular hole into the left-middle of the discount strip only.
class _DiscountNotchClipper extends CustomClipper<Path> {
  const _DiscountNotchClipper({
    required this.notchRadius,
    required this.cardRadius,
  });

  final double notchRadius;
  final double cardRadius;

  @override
  Path getClip(Size size) {
    final midY = size.height / 2;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - cardRadius, 0)
      ..arcToPoint(
        Offset(size.width, cardRadius),
        radius: Radius.circular(cardRadius),
      )
      ..lineTo(size.width, size.height - cardRadius)
      ..arcToPoint(
        Offset(size.width - cardRadius, size.height),
        radius: Radius.circular(cardRadius),
      )
      ..lineTo(0, size.height)
      ..lineTo(0, midY + notchRadius)
      ..arcToPoint(
        Offset(0, midY - notchRadius),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(0, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _DiscountNotchClipper oldClipper) {
    return oldClipper.notchRadius != notchRadius ||
        oldClipper.cardRadius != cardRadius;
  }
}
