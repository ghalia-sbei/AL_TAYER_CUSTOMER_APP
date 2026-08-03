import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/core/widgets/profile_settings_card.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/models/wallet_transaction_filter.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/view_models/my_wallet/my_wallet_cubit.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/view_models/my_wallet/my_wallet_state.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/transaction_card.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/widgets/wallet_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MyWalletView extends StatefulWidget {
  const MyWalletView({super.key});

  @override
  State<MyWalletView> createState() => _MyWalletViewState();
}

class _MyWalletViewState extends State<MyWalletView> {
  @override
  void initState() {
    super.initState();
    context.read<MyWalletCubit>().load();
  }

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
          child: BlocConsumer<MyWalletCubit, MyWalletState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.errorMessage != null && state.wallet != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                context.read<MyWalletCubit>().clearError();
              }
            },
            builder: (context, state) {
              if (state.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == MyWalletStatus.failure &&
                  state.wallet == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage ?? 'تعذر تحميل المحفظة',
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
                              context.read<MyWalletCubit>().load(),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final wallet = state.wallet;
              final currencyLabel = wallet?.currencyLabel ?? 'ل.س';

              return GestureDetector(
                onTap: () => context.read<MyWalletCubit>().closeFilterMenu(),
                behavior: HitTestBehavior.deferToChild,
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  children: [
                    WalletCard(
                      balanceLabel: wallet?.balanceLabel ?? '0 ل.س',
                      onTopUpPressed: () =>
                          context.pushNamed(RouteNames.walletTopUp),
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
                            if (state.isRefreshingTransactions)
                              const Padding(
                                padding: EdgeInsets.only(top: 24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (state.isEmptyTransactions)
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
                              for (final tx in state.transactions) ...[
                                TransactionCard(
                                  amountLabel: tx.amountLabel(
                                    currencyLabel: currencyLabel,
                                  ),
                                  description: tx.displayDescription,
                                  type: tx.isCredit
                                      ? TransactionCardType.incoming
                                      : TransactionCardType.outgoing,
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
                            _buildFilterHeader(state),
                          ],
                        ),
                        if (state.isFilterOpen)
                          Positioned(
                            top: 32,
                            left: 0,
                            width: 140,
                            child: _buildFilterMenu(state),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterHeader(MyWalletState state) {
    const radius = 8.0;

    return GestureDetector(
      onTap: () => context.read<MyWalletCubit>().toggleFilterMenu(),
      child: Container(
        width: 140,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.gray50,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.gray200),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                state.selectedFilter.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.arabicRegular14.copyWith(
                  color: AppColors.gray950,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              state.isFilterOpen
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

  Widget _buildFilterMenu(MyWalletState state) {
    const radius = 8.0;
    final selected = state.selectedFilter;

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
            for (final option in WalletTransactionFilter.valuesInUi)
              InkWell(
                onTap: () =>
                    context.read<MyWalletCubit>().selectFilter(option),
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
                    border: option == selected
                        ? Border.all(color: AppColors.primary500)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.arabicRegular12.copyWith(
                            color: option == selected
                                ? AppColors.primary500
                                : AppColors.gray950,
                          ),
                        ),
                      ),
                      if (option == selected)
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
