import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_checkbox.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/order_driver_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

enum _RateDriverLikeOption {
  punctuality,
  niceTreatment,
  goodCommunication,
  shipmentCare,
}

extension _RateDriverLikeOptionX on _RateDriverLikeOption {
  String get label => switch (this) {
    _RateDriverLikeOption.punctuality => 'الالتزام بالوقت',
    _RateDriverLikeOption.niceTreatment => 'التعامل اللطيف',
    _RateDriverLikeOption.goodCommunication => 'التواصل الجيد',
    _RateDriverLikeOption.shipmentCare => 'الحفاظ على الشحنة',
  };
}

class RateDriverView extends StatefulWidget {
  const RateDriverView({super.key});

  @override
  State<RateDriverView> createState() => _RateDriverViewState();
}

class _RateDriverViewState extends State<RateDriverView> {
  static const _maxStars = 5;

  late final TextEditingController _notesController;
  int _rating = 4;
  final Set<_RateDriverLikeOption> _selectedLikes = {
    _RateDriverLikeOption.punctuality,
  };

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _toggleLike(_RateDriverLikeOption option) {
    setState(() {
      if (_selectedLikes.contains(option)) {
        _selectedLikes.remove(option);
      } else {
        _selectedLikes.add(option);
      }
    });
  }

  void _confirmRating() {
    // Rating API will be wired later.
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'تقييم السائق',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  OrderDriverCard(
                    action: OrderDriverCardAction.bookmark,
                    onBookmarkPressed: () {
                      // Wired when bookmark-driver flow is ready.
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'كيف كانت تجربتك؟',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StarRatingRow(
                    rating: _rating,
                    maxStars: _maxStars,
                    onChanged: (value) => setState(() => _rating = value),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'ماذا أعجبك؟',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'فيك تختار أكثر من خيار',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicRegular14.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final option in _RateDriverLikeOption.values) ...[
                    _LikeOptionTile(
                      label: option.label,
                      value: _selectedLikes.contains(option),
                      onChanged: (_) => _toggleLike(option),
                    ),
                    if (option != _RateDriverLikeOption.values.last)
                      const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 20),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'ملاحظات إضافية',
                          style: AppTextStyles.arabicBold22.copyWith(
                            color: AppColors.gray950,
                          ),
                        ),
                        TextSpan(
                          text: ' (اختياري)',
                          style: AppTextStyles.arabicRegular16.copyWith(
                            color: AppColors.gray400,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _notesController,
                    showLabel: false,
                    hintText: '... السائق مهذّب، المظهر جيد',
                    showSupportingText: false,
                    minLines: 4,
                    maxLines: 6,
                    width: double.infinity,
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              color: AppColors.white,
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
              child: AppButton(
                text: 'تأكيد التقييم',
                type: AppButtonType.primary,
                size: AppButtonSize.large,
                isExpanded: true,
                textStyle: AppTextStyles.arabicBold18,
                onPressed: _confirmRating,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarRatingRow extends StatelessWidget {
  const _StarRatingRow({
    required this.rating,
    required this.maxStars,
    required this.onChanged,
  });

  final int rating;
  final int maxStars;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= maxStars; i++) ...[
          if (i > 1) const SizedBox(width: 8),
          GestureDetector(
            onTap: () => onChanged(i),
            behavior: HitTestBehavior.opaque,
            child: SvgPicture.asset(
              i <= rating ? AppAssets.fabFilledStarIcon : AppAssets.fabStarIcon,
              width: 28,
              height: 28,
            ),
          ),
        ],
        const Spacer(),
        Text(
          '$rating من $maxStars',
          style: AppTextStyles.arabicRegular12.copyWith(
            color: AppColors.gray700,
          ),
        ),
      ],
    );
  }
}

class _LikeOptionTile extends StatelessWidget {
  const _LikeOptionTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value ? AppColors.primary500 : AppColors.gray100,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular16.copyWith(
                    color: AppColors.gray950,
                  ),
                ),
              ),
              AppCheckbox(
                value: value,
                onChanged: onChanged,
                size: 18,
                hitExtent: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
