import 'package:al_tayer_customer_app/features/coupons/data/models/responses/coupon_model.dart';

enum MyCouponsStatus { initial, loading, success, failure }

enum MyCouponsAction { none, redeem }

class MyCouponsState {
  const MyCouponsState({
    this.status = MyCouponsStatus.initial,
    this.active = const [],
    this.expired = const [],
    this.selectedTab = 0,
    this.action = MyCouponsAction.none,
    this.errorMessage,
    this.successMessage,
  });

  final MyCouponsStatus status;
  final List<CouponModel> active;
  final List<CouponModel> expired;
  final int selectedTab;
  final MyCouponsAction action;
  final String? errorMessage;
  final String? successMessage;

  bool get isLoading => status == MyCouponsStatus.loading;
  bool get isRedeeming => action == MyCouponsAction.redeem;
  bool get isExpiredTab => selectedTab == 1;

  List<CouponModel> get currentCoupons =>
      isExpiredTab ? expired : active;

  MyCouponsState copyWith({
    MyCouponsStatus? status,
    List<CouponModel>? active,
    List<CouponModel>? expired,
    int? selectedTab,
    MyCouponsAction? action,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return MyCouponsState(
      status: status ?? this.status,
      active: active ?? this.active,
      expired: expired ?? this.expired,
      selectedTab: selectedTab ?? this.selectedTab,
      action: action ?? this.action,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }
}
