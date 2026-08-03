import 'package:al_tayer_customer_app/features/referral/data/models/responses/referral_info_model.dart';

enum ReferralStatus { initial, loading, success, failure }

class ReferralState {
  const ReferralState({
    this.status = ReferralStatus.initial,
    this.info,
    this.errorMessage,
  });

  final ReferralStatus status;
  final ReferralInfoModel? info;
  final String? errorMessage;

  bool get isLoading => status == ReferralStatus.loading;

  ReferralState copyWith({
    ReferralStatus? status,
    ReferralInfoModel? info,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReferralState(
      status: status ?? this.status,
      info: info ?? this.info,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
