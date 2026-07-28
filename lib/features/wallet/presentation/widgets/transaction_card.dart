import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum TransactionCardType { incoming, outgoing }

class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.amountLabel,
    required this.description,
    required this.type,
    required this.dateLabel,
    this.onTap,
  });

  final String amountLabel;
  final String description;
  final TransactionCardType type;
  final String dateLabel;
  final VoidCallback? onTap;

  static const double _radius = 12;
  static const double _iconCircleSize = 40;
  static const double _iconSize = 22;

  bool get _isIncoming => type == TransactionCardType.incoming;

  @override
  Widget build(BuildContext context) {
    final amountColor = _isIncoming ? AppColors.success500 : AppColors.error500;
    final iconAsset = _isIncoming
        ? AppAssets.transactionMoneyReceiveIcon
        : AppAssets.transactionMoneySendIcon;
    final iconBackground = _isIncoming
        ? AppColors.success50
        : AppColors.error100;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: _iconCircleSize,
                  height: _iconCircleSize,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    iconAsset,
                    width: _iconSize,
                    height: _iconSize,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              amountLabel,
                              textAlign: TextAlign.right,
                              style: AppTextStyles.arabicBold16.copyWith(
                                color: amountColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            dateLabel,
                            style: AppTextStyles.arabicRegular10.copyWith(
                              color: AppColors.gray400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.arabicRegular12.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
