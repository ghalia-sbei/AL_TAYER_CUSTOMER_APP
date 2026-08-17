import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Maps brand-teal logo fills to white; orange cube stays unchanged.
class _LogoOnTealMapper extends ColorMapper {
  const _LogoOnTealMapper();

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    if (color.toARGB32() == AppColors.primary500.toARGB32()) {
      return AppColors.white;
    }
    return color;
  }
}

class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.balanceLabel,
    this.onTopUpPressed,
  });

  final String balanceLabel;
  final VoidCallback? onTopUpPressed;

  static const double _radius = 16;
  static const double _height = 160;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: SizedBox(
          height: _height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(AppAssets.splashBackground, fit: BoxFit.cover),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: SvgPicture.asset(
                        AppAssets.horizlogo,
                        height: 28,
                        colorMapper: const _LogoOnTealMapper(),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'رصيد المحفظة',
                                textAlign: TextAlign.right,
                                style: AppTextStyles.arabicRegular12.copyWith(
                                  color: AppColors.primary50,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  balanceLabel,
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: AppTextStyles.arabicBold32.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AppButton(
                          text: 'شحن رصيد',
                          type: AppButtonType.secondary,
                          size: AppButtonSize.small,
                          onPressed: onTopUpPressed,
                          showIcon: true,
                          iconPosition: AppButtonIconPosition.left,
                          icon: Text(
                            '+',
                            style: AppTextStyles.arabicBold14.copyWith(
                              color: AppColors.primary50,
                              height: 1,
                            ),
                          ),
                          backgroundColor: AppColors.primary500,
                          borderColor: AppColors.primary600,
                          foregroundColor: AppColors.white,
                          textStyle: AppTextStyles.arabicBold14.copyWith(
                            color: AppColors.primary50,
                          ),
                          borderRadius: 6,
                          horizontalPadding: 8,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
