import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

enum OrderTypeCardState { defaultState, selected }

class OrderTypeCard extends StatelessWidget {
  const OrderTypeCard({
    super.key,
    required this.title,
    required this.description,
    required this.priceLabel,
    this.showTag = false,
    this.tagLabel = 'موصى به',
    this.state = OrderTypeCardState.defaultState,
    this.onTap,
  });

  final String title;
  final String description;
  final String priceLabel;
  final bool showTag;
  final String tagLabel;
  final OrderTypeCardState state;
  final VoidCallback? onTap;

  static const double _radius = 12;

  bool get _isSelected => state == OrderTypeCardState.selected;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(_radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(
                color: _isSelected ? AppColors.primary500 : AppColors.gray200,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: AppTextStyles.arabicBold14.copyWith(
                              color: AppColors.gray950,
                            ),
                          ),
                          if (showTag) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accent500,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                tagLabel,
                                style: AppTextStyles.arabicRegular8.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: AppTextStyles.arabicRegular12.copyWith(
                          color: AppColors.gray400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  priceLabel,
                  style: AppTextStyles.arabicBold14.copyWith(
                    color: AppColors.primary500,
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
