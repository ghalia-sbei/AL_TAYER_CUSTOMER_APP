import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/widgets/coupon_card.dart';
import 'package:flutter/material.dart';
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
  /// Toggle to preview the empty active-coupons state.
  static const bool _showEmptyActive = false;

  /// Toggle to preview the empty expired-coupons state.
  static const bool _showEmptyExpired = false;

  final _promoController = TextEditingController();
  var _selectedTab = 0; // 0 = فعال, 1 = منتهي

  final _activeCoupons = <_CouponItem>[
    const _CouponItem(
      code: 'ALTAYER22',
      discountPercent: 15,
      expiryDateLabel: '28/09/2026',
    ),
    const _CouponItem(
      code: 'ALTAYER22',
      discountPercent: 40,
      expiryDateLabel: '28/09/2026',
    ),
    const _CouponItem(
      code: 'ALTAYER22',
      discountPercent: 15,
      expiryDateLabel: '28/09/2026',
    ),
  ];

  final _expiredCoupons = <_CouponItem>[
    const _CouponItem(
      code: 'ALTAYER22',
      discountPercent: 40,
      expiryDateLabel: '28/09/2026',
      isExpired: true,
    ),
    const _CouponItem(
      code: 'ALTAYER22',
      discountPercent: 15,
      expiryDateLabel: '28/09/2026',
      isExpired: true,
    ),
    const _CouponItem(
      code: 'ALTAYER22',
      discountPercent: 40,
      expiryDateLabel: '28/09/2026',
      isExpired: true,
    ),
  ];

  bool get _isAddCouponMode => widget.mode == CouponsViewMode.addCoupon;

  List<_CouponItem> get _activeList =>
      _showEmptyActive ? const [] : _activeCoupons;

  List<_CouponItem> get _expiredList =>
      _showEmptyExpired ? const [] : _expiredCoupons;

  List<_CouponItem> get _currentCoupons {
    if (_isAddCouponMode) return _activeList;
    return _selectedTab == 0 ? _activeList : _expiredList;
  }

  bool get _isEmpty => _currentCoupons.isEmpty;

  bool get _isExpiredTab => !_isAddCouponMode && _selectedTab == 1;

  bool get _showPromoInput => _isAddCouponMode || !_isExpiredTab;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyCoupon(String code) {
    if (_isAddCouponMode) {
      context.pop(code);
      return;
    }
  }

  PreferredSizeWidget _buildAppBar() {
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
        'فعال (${_activeList.length})',
        'منتهي (${_expiredList.length})',
      ],
      selectedIndex: _selectedTab,
      onChanged: (index) => setState(() => _selectedTab = index),
      onBackPressed: () => context.pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: _buildAppBar(),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_showPromoInput) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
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
                        pressedBackgroundColor: AppColors.accent600,
                        textStyle: AppTextStyles.arabicBold18,
                        onPressed: () {
                          final code = _promoController.text.trim();
                          if (code.isEmpty) return;
                          _applyCoupon(code);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Expanded(
                child: _isEmpty ? _buildEmptyState() : _buildCouponsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_isExpiredTab) {
      return const Center(
        child: EmptyComponent(
          iconAsset: AppAssets.emptyExpiredCouponsIcon,
          text: 'ما في كوبونات منتهية',
          text2:
              'ما في عندك أي كوبونات قديمة أو مستخدمة سابقاً. الكوبونات بتظهر هون تلقائياً بس تنتهي مدتها أو تستهلكها بطلباتك.',
          button: false,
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

  Widget _buildCouponsList() {
    final coupons = _currentCoupons;
    return ListView.separated(
      clipBehavior: Clip.none,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: coupons.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final coupon = coupons[index];
        return CouponCard(
          code: coupon.code,
          discountPercent: coupon.discountPercent,
          expiryDateLabel: coupon.expiryDateLabel,
          isExpired: coupon.isExpired,
          showButton: _isAddCouponMode,
          onApplyPressed: () => _applyCoupon(coupon.code),
        );
      },
    );
  }
}

class _CouponItem {
  const _CouponItem({
    required this.code,
    required this.discountPercent,
    required this.expiryDateLabel,
    this.isExpired = false,
  });

  final String code;
  final int discountPercent;
  final String expiryDateLabel;
  final bool isExpired;
}
