import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/core/widgets/profile_settings_card.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/transaction_card.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/wallet_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MyWalletView extends StatefulWidget {
  const MyWalletView({super.key});

  @override
  State<MyWalletView> createState() => _MyWalletViewState();
}

class _MyWalletViewState extends State<MyWalletView> {
  static const _filters = [
    'الكل',
    'استرداد',
    'مكافآت',
    'شحن المحفظة',
    'مدفوعات',
    'وارد',
    'صادر',
  ];

  static const _transactions = [
    _TransactionItem(
      amountLabel: '+300 ل.س',
      description: 'تم شحنها عن طريق MTN Cash',
      type: TransactionCardType.incoming,
      dateLabel: '20/06/2026',
    ),
    _TransactionItem(
      amountLabel: '-300 ل.س',
      description: 'تم انفاقها على الطلب #22323',
      type: TransactionCardType.outgoing,
      dateLabel: '20/06/2026',
    ),
  ];

  /// Set to `true` to preview the empty transactions state.
  static const bool _showEmptyTransactions = false;

  var _selectedFilter = _filters.first;
  var _isFilterOpen = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'محفظتي',
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            children: [
              WalletCard(
                balanceLabel: '1500 ل.س',
                onTopUpPressed: () => context.pushNamed(RouteNames.walletTopUp),
              ),
              const SizedBox(height: 18),
              ProfileSettingsCard(
                title: 'طرق الدفع',
                iconAsset: AppAssets.profilePaymentMethodsIcon,
                onTap: () {},
              ),
              const SizedBox(height: 30),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 60),
                      if (_showEmptyTransactions)
                        const Padding(
                          padding: EdgeInsets.only(top: 24),
                          child: EmptyComponent(
                            iconAsset: AppAssets.emptyTransactionsIcon,
                            text: 'ما في معاملات حالياً',
                            text2:
                                'أول عملية شحن أو دفعة أو مكافأة رح تظهر هون مباشرة حتى تتابع حركة محفظتك بسهولة.',
                          ),
                        )
                      else
                        for (final tx in _transactions) ...[
                          TransactionCard(
                            amountLabel: tx.amountLabel,
                            description: tx.description,
                            type: tx.type,
                            dateLabel: tx.dateLabel,
                          ),
                          const SizedBox(height: 8),
                        ],
                      const SizedBox(height: 16),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          'سجل المعاملات',
                          textAlign: TextAlign.right,
                          style: AppTextStyles.arabicBold22.copyWith(
                            color: AppColors.gray950,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _buildFilterHeader(),
                    ],
                  ),
                  if (_isFilterOpen)
                    Positioned(
                      top: 32,
                      left: 0,
                      width: 110,
                      child: _buildFilterMenu(),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterHeader() {
    const radius = 8.0;

    return GestureDetector(
      onTap: () => setState(() => _isFilterOpen = !_isFilterOpen),
      child: Container(
        width: 130,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.gray50,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.gray200),
        ),
        child: Row(
          children: [
            Text(
              _selectedFilter,
              style: AppTextStyles.arabicRegular14.copyWith(
                color: AppColors.gray950,
              ),
            ),
            const Spacer(),
            Icon(
              _isFilterOpen
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: AppColors.gray900,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterMenu() {
    const radius = 8.0;

    return Material(
      color: AppColors.gray50,
      elevation: 6,
      shadowColor: AppColors.gray950.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.gray200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in _filters)
              InkWell(
                onTap: () => setState(() {
                  _selectedFilter = option;
                  _isFilterOpen = false;
                }),
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: option == _selectedFilter
                        ? Border.all(color: AppColors.primary500)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.arabicRegular12.copyWith(
                            color: option == _selectedFilter
                                ? AppColors.primary500
                                : AppColors.gray950,
                          ),
                        ),
                      ),
                      if (option == _selectedFilter)
                        const Icon(
                          Icons.check,
                          size: 14,
                          color: AppColors.primary500,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TransactionItem {
  const _TransactionItem({
    required this.amountLabel,
    required this.description,
    required this.type,
    required this.dateLabel,
  });

  final String amountLabel;
  final String description;
  final TransactionCardType type;
  final String dateLabel;
}
