import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/coupons/data/models/responses/coupon_model.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/view_models/my_coupons/my_coupons_cubit.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/view_models/my_coupons/my_coupons_state.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/widgets/coupon_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

enum CouponsViewMode { myCoupons, addCoupon }

class MyCouponsView extends StatefulWidget {
  const MyCouponsView({
    super.key,
    this.mode = CouponsViewMode.myCoupons,
  });

  final CouponsViewMode mode;

  @override
  State<MyCouponsView> createState() => _MyCouponsViewState();
}

class _MyCouponsViewState extends State<MyCouponsView> {
  final _promoController = TextEditingController();

  bool get _isAddCouponMode => widget.mode == CouponsViewMode.addCoupon;

  @override
  void initState() {
    super.initState();
    context.read<MyCouponsCubit>().load();
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _onApplyPressed(String code) {
    if (_isAddCouponMode) {
      context.pop(code);
      return;
    }
    context.read<MyCouponsCubit>().redeemCoupon(code);
  }

  PreferredSizeWidget _buildAppBar(MyCouponsState state) {
    if (_isAddCouponMode) {
      return AppBarTitleBack(
        title: 'إضافة كوبون',
        backgroundColor: AppColors.white,
        onBackPressed: () => context.pop(),
      );
    }

    return AppBarTitleTabsBack(
      title: 'كوبوناتي',
      labels: [
        'فعال (${state.active.length})',
        'منتهي (${state.expired.length})',
      ],
      selectedIndex: state.selectedTab,
      onChanged: (index) => context.read<MyCouponsCubit>().selectTab(index),
      onBackPressed: () => context.pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<MyCouponsCubit, MyCouponsState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage ||
            previous.successMessage != current.successMessage,
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppSnackbar.show(
              context,
              text: state.errorMessage!,
              type: AppSnackbarType.error,
            );
            context.read<MyCouponsCubit>().clearMessages();
          } else if (state.successMessage != null) {
            AppSnackbar.show(
              context,
              text: state.successMessage!,
              type: AppSnackbarType.success,
            );
            context.read<MyCouponsCubit>().clearMessages();
            _promoController.clear();
          }
        },
        builder: (context, state) {
          final showPromoInput = _isAddCouponMode || !state.isExpiredTab;
          final coupons = _isAddCouponMode ? state.active : state.currentCoupons;
          final isEmpty = coupons.isEmpty;

          return Scaffold(
            backgroundColor: AppColors.gray100,
            appBar: _buildAppBar(state),
            body: SafeArea(
              child: state.isLoading && state.active.isEmpty && state.expired.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : state.status == MyCouponsStatus.failure &&
                          state.active.isEmpty &&
                          state.expired.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  state.errorMessage ?? 'تعذر تحميل الكوبونات',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.arabicRegular14.copyWith(
                                    color: AppColors.gray700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                AppButton(
                                  text: 'إعادة المحاولة',
                                  type: AppButtonType.primary,
                                  size: AppButtonSize.large,
                                  isExpanded: false,
                                  onPressed: () =>
                                      context.read<MyCouponsCubit>().load(),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (showPromoInput) ...[
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      24,
                                      24,
                                      24,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: AppTextField(
                                            controller: _promoController,
                                            showLabel: false,
                                            showSupportingText: false,
                                            hintText: 'أدخل الرمز الترويجي',
                                            width: double.infinity,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        AppButton(
                                          text: 'تطبيق',
                                          type: AppButtonType.primary,
                                          size: AppButtonSize.large,
                                          buttonHeight: 40,
                                          backgroundColor: AppColors.accent500,
                                          pressedBackgroundColor:
                                              AppColors.accent600,
                                          textStyle: AppTextStyles.arabicBold18,
                                          onPressed: state.isRedeeming
                                              ? null
                                              : () {
                                                  final code = _promoController
                                                      .text
                                                      .trim();
                                                  if (code.isEmpty) {
                                                    AppSnackbar.show(
                                                      context,
                                                      text:
                                                          'أدخل رمز الكوبون أولاً.',
                                                      type: AppSnackbarType
                                                          .warning,
                                                    );
                                                    return;
                                                  }
                                                  _onApplyPressed(code);
                                                },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                                Expanded(
                                  child: isEmpty
                                      ? _buildEmptyState(state)
                                      : _buildCouponsList(
                                          coupons,
                                          topPadding: showPromoInput ? 0 : 24,
                                        ),
                                ),
                              ],
                            ),
                            if (state.isRedeeming)
                              const Positioned.fill(
                                child: ColoredBox(
                                  color: Color(0x33000000),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                              ),
                          ],
                        ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(MyCouponsState state) {
    if (!_isAddCouponMode && state.isExpiredTab) {
      return const Center(
        child: EmptyComponent(
          iconAsset: AppAssets.emptyExpiredCouponsIcon,
          text: 'ما في كوبونات منتهية',
          text2:
              'ما في عندك أي كوبونات قديمة أو مستخدمة سابقاً. الكوبونات بتظهر هون تلقائياً بس تنتهي مدتها أو تستهلكها بطلباتك.',
          button: false,
          iconWidth: 120,
          iconHeight: 120,
        ),
      );
    }

    return const Center(
      child: EmptyComponent(
        iconAsset: AppAssets.emptyCouponsIcon,
        text: 'ما في كوبونات',
        text2:
            'لسه ما عندك كوبونات محفوظة هون. تابع عروضنا دايماً، واكتب الكود هاد ببيتك لتجهّز حسمك وتوفر بطلبك القادم.',
        button: false,
      ),
    );
  }

  Widget _buildCouponsList(
    List<CouponModel> coupons, {
    double topPadding = 0,
  }) {
    return ListView.separated(
      clipBehavior: Clip.none,
      padding: EdgeInsets.fromLTRB(24, topPadding, 24, 24),
      itemCount: coupons.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final coupon = coupons[index];
        return CouponCard(
          code: coupon.code,
          discountType: coupon.discountType,
          discountDisplay: coupon.discountDisplay,
          discountUnitLabel: coupon.discountUnitLabel,
          expiryDateLabel: coupon.expiryDateLabel,
          isExpired: coupon.isExpired,
          showButton: _isAddCouponMode,
          onApplyPressed: () => _onApplyPressed(coupon.code),
        );
      },
    );
  }
}
