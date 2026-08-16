import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_checkbox.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/order_driver_card.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/rate_driver_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/rate_driver/rate_driver_cubit.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/rate_driver/rate_driver_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class RateDriverView extends StatefulWidget {
  const RateDriverView({super.key, required this.args});

  final RateDriverArgs args;

  @override
  State<RateDriverView> createState() => _RateDriverViewState();
}

class _RateDriverViewState extends State<RateDriverView> {
  static const _maxStars = 5;

  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    context.read<RateDriverCubit>().loadTags();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _confirmRating() {
    context.read<RateDriverCubit>().submit(comment: _notesController.text);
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
        body: BlocConsumer<RateDriverCubit, RateDriverState>(
          listenWhen: (previous, current) =>
              previous.errorMessage != current.errorMessage ||
              previous.successMessage != current.successMessage ||
              previous.status != current.status,
          listener: (context, state) {
            if (state.successMessage != null) {
              AppSnackbar.show(
                context,
                text: state.successMessage!,
                type: AppSnackbarType.success,
              );
              context.read<RateDriverCubit>().clearMessages();
              context.pop(true);
              return;
            }

            if (state.errorMessage != null) {
              AppSnackbar.show(
                context,
                text: state.errorMessage!,
                type: AppSnackbarType.error,
              );
              context.read<RateDriverCubit>().clearMessages();
            }
          },
          builder: (context, state) {
            if (state.isLoading && state.tags.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == RateDriverStatus.failure &&
                state.tags.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.errorMessage ?? 'تعذر تحميل خيارات التقييم'),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () =>
                          context.read<RateDriverCubit>().loadTags(),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      OrderDriverCard(
                        name: widget.args.driverName ?? 'السائق',
                        imageUrl: widget.args.driverAvatarUrl,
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
                        rating: state.rating,
                        maxStars: _maxStars,
                        onChanged: (value) =>
                            context.read<RateDriverCubit>().setRating(value),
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
                      for (var i = 0; i < state.tags.length; i++) ...[
                        _LikeOptionTile(
                          label: state.tags[i].name,
                          value: state.selectedTagIds.contains(
                            state.tags[i].id,
                          ),
                          onChanged: (_) => context
                              .read<RateDriverCubit>()
                              .toggleTag(state.tags[i].id),
                        ),
                        if (i != state.tags.length - 1)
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
                    state: state.isSubmitting
                        ? AppButtonState.disabled
                        : AppButtonState.enabled,
                    onPressed: state.isSubmitting ? null : _confirmRating,
                  ),
                ),
              ],
            );
          },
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
