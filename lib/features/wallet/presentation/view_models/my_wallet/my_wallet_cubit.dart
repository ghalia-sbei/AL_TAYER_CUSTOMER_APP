import 'package:al_tayer_customer_app/features/wallet/data/repositories/wallet_repository.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/models/wallet_transaction_filter.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/view_models/my_wallet/my_wallet_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWalletCubit extends Cubit<MyWalletState> {
  MyWalletCubit(this._repository) : super(const MyWalletState());

  final WalletRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: MyWalletStatus.loading,
        clearError: true,
      ),
    );

    final walletResult = await _repository.getWallet();
    if (walletResult.isLeft()) {
      emit(
        state.copyWith(
          status: MyWalletStatus.failure,
          errorMessage: walletResult.fold((l) => l.message, (_) => null),
        ),
      );
      return;
    }

    final wallet = walletResult.getOrElse(() => throw StateError('wallet'));
    emit(state.copyWith(wallet: wallet, clearError: true));

    await _loadTransactions(showRefreshing: false);
  }

  Future<void> selectFilter(WalletTransactionFilter filter) async {
    if (filter == state.selectedFilter) {
      emit(state.copyWith(isFilterOpen: false));
      return;
    }

    emit(
      state.copyWith(
        selectedFilter: filter,
        isFilterOpen: false,
        clearError: true,
      ),
    );
    await _loadTransactions(showRefreshing: true);
  }

  void toggleFilterMenu() {
    emit(state.copyWith(isFilterOpen: !state.isFilterOpen));
  }

  void closeFilterMenu() {
    if (state.isFilterOpen) {
      emit(state.copyWith(isFilterOpen: false));
    }
  }

  Future<void> _loadTransactions({required bool showRefreshing}) async {
    if (showRefreshing) {
      emit(state.copyWith(isRefreshingTransactions: true, clearError: true));
    }

    final filter = state.selectedFilter;
    final result = await _repository.getTransactions(
      type: filter.type,
      direction: filter.direction,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: state.wallet == null
              ? MyWalletStatus.failure
              : MyWalletStatus.success,
          isRefreshingTransactions: false,
          errorMessage: failure.message,
        ),
      ),
      (transactions) => emit(
        state.copyWith(
          status: MyWalletStatus.success,
          transactions: transactions,
          isRefreshingTransactions: false,
          clearError: true,
        ),
      ),
    );
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
