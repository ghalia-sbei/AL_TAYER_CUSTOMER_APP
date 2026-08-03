import 'package:al_tayer_customer_app/features/wallet/data/models/responses/wallet_model.dart';
import 'package:al_tayer_customer_app/features/wallet/data/models/responses/wallet_transaction_model.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/models/wallet_transaction_filter.dart';

enum MyWalletStatus { initial, loading, success, failure }

class MyWalletState {
  const MyWalletState({
    this.status = MyWalletStatus.initial,
    this.wallet,
    this.transactions = const [],
    this.selectedFilter = WalletTransactionFilter.all,
    this.isFilterOpen = false,
    this.isRefreshingTransactions = false,
    this.errorMessage,
  });

  final MyWalletStatus status;
  final WalletModel? wallet;
  final List<WalletTransactionModel> transactions;
  final WalletTransactionFilter selectedFilter;
  final bool isFilterOpen;
  final bool isRefreshingTransactions;
  final String? errorMessage;

  bool get isLoading => status == MyWalletStatus.loading && wallet == null;
  bool get isEmptyTransactions => transactions.isEmpty;

  MyWalletState copyWith({
    MyWalletStatus? status,
    WalletModel? wallet,
    List<WalletTransactionModel>? transactions,
    WalletTransactionFilter? selectedFilter,
    bool? isFilterOpen,
    bool? isRefreshingTransactions,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MyWalletState(
      status: status ?? this.status,
      wallet: wallet ?? this.wallet,
      transactions: transactions ?? this.transactions,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      isFilterOpen: isFilterOpen ?? this.isFilterOpen,
      isRefreshingTransactions:
          isRefreshingTransactions ?? this.isRefreshingTransactions,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
