import 'package:al_tayer_customer_app/features/coupons/data/models/requests/redeem_coupon_request_model.dart';
import 'package:al_tayer_customer_app/features/coupons/data/repositories/coupons_repository.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/view_models/my_coupons/my_coupons_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyCouponsCubit extends Cubit<MyCouponsState> {
  MyCouponsCubit(this._repository) : super(const MyCouponsState());

  final CouponsRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: MyCouponsStatus.loading,
        clearError: true,
        clearSuccess: true,
        action: MyCouponsAction.none,
      ),
    );

    final result = await _repository.getMyCoupons();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: MyCouponsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(
        state.copyWith(
          status: MyCouponsStatus.success,
          active: data.active,
          expired: data.expired,
          clearError: true,
        ),
      ),
    );
  }

  void selectTab(int index) {
    emit(state.copyWith(selectedTab: index));
  }

  Future<void> redeemCoupon(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;

    emit(
      state.copyWith(
        action: MyCouponsAction.redeem,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.redeemCoupon(
      RedeemCouponRequestModel(code: trimmed),
    );

    if (result.isLeft()) {
      emit(
        state.copyWith(
          action: MyCouponsAction.none,
          errorMessage: result.fold((l) => l.message, (_) => null),
        ),
      );
      return;
    }

    final message = result.getOrElse(() => 'أضفنا الكوبون لقائمتك!');
    emit(
      state.copyWith(
        action: MyCouponsAction.none,
        successMessage: message,
      ),
    );
    await load();
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
