import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/cancellation_reason_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderDetailState {
  const OrderDetailState({
    this.order,
    this.isLoading = false,
    this.isCancelling = false,
    this.errorMessage,
    this.successMessage,
  });

  final OrderModel? order;
  final bool isLoading;
  final bool isCancelling;
  final String? errorMessage;
  final String? successMessage;

  OrderDetailState copyWith({
    OrderModel? order,
    bool? isLoading,
    bool? isCancelling,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return OrderDetailState(
      order: order ?? this.order,
      isLoading: isLoading ?? this.isLoading,
      isCancelling: isCancelling ?? this.isCancelling,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(this._repository, {required this.orderId})
      : super(const OrderDetailState());

  final OrdersRepository _repository;
  final int orderId;

  void clearError() => emit(state.copyWith(clearError: true));
  void clearSuccess() => emit(state.copyWith(clearSuccess: true));

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _repository.getOrder(orderId);
    result.fold(
      (f) => emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      (order) => emit(state.copyWith(isLoading: false, order: order)),
    );
  }

  Future<Either<Failure, CancellationReasonsGroupedModel>>
      loadCancellationReasons() {
    return _repository.getCancellationReasons();
  }

  Future<void> cancelOrder({
    required int cancellationReasonId,
    String? description,
  }) async {
    emit(state.copyWith(isCancelling: true, clearError: true));
    final result = await _repository.cancelOrder(
      orderId,
      cancellationReasonId: cancellationReasonId,
      description: description,
    );
    result.fold(
      (f) => emit(state.copyWith(
        isCancelling: false,
        errorMessage: f.message,
      )),
      (message) {
        emit(state.copyWith(
          isCancelling: false,
          successMessage: message,
        ));
        load();
      },
    );
  }
}
