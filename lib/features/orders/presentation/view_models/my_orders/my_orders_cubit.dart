import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyOrdersState {
  const MyOrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.currentPage = 1,
    this.hasMore = true,
    this.selectedTab = 'all',
    this.errorMessage,
  });

  final List<OrderModel> orders;
  final bool isLoading;
  final int currentPage;
  final bool hasMore;
  final String selectedTab;
  final String? errorMessage;

  MyOrdersState copyWith({
    List<OrderModel>? orders,
    bool? isLoading,
    int? currentPage,
    bool? hasMore,
    String? selectedTab,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MyOrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      selectedTab: selectedTab ?? this.selectedTab,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class MyOrdersCubit extends Cubit<MyOrdersState> {
  MyOrdersCubit(this._repository) : super(const MyOrdersState());

  final OrdersRepository _repository;

  static const _tabValues = ['all', 'scheduled', 'ongoing', 'completed', 'cancelled'];

  void clearError() => emit(state.copyWith(clearError: true));

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _repository.listOrders(
      tab: state.selectedTab,
      page: 1,
    );
    result.fold(
      (f) => emit(state.copyWith(
        isLoading: false,
        errorMessage: f.message,
      )),
      (page) => emit(state.copyWith(
        isLoading: false,
        orders: page.orders,
        currentPage: page.currentPage,
        hasMore: page.hasMore,
      )),
    );
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    emit(state.copyWith(isLoading: true));
    final result = await _repository.listOrders(
      tab: state.selectedTab,
      page: state.currentPage + 1,
    );
    result.fold(
      (f) => emit(state.copyWith(
        isLoading: false,
        errorMessage: f.message,
      )),
      (page) => emit(state.copyWith(
        isLoading: false,
        orders: [...state.orders, ...page.orders],
        currentPage: page.currentPage,
        hasMore: page.hasMore,
      )),
    );
  }

  void selectTab(int index) {
    final tab = _tabValues[index.clamp(0, _tabValues.length - 1)];
    if (tab == state.selectedTab) return;
    emit(state.copyWith(selectedTab: tab, orders: const [], currentPage: 1));
    load();
  }
}
