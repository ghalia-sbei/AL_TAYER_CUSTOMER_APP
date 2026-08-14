import 'package:al_tayer_customer_app/features/referral/data/repositories/referral_repository.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/view_models/referral/referral_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReferralCubit extends Cubit<ReferralState> {
  ReferralCubit(this._repository) : super(const ReferralState());

  final ReferralRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: ReferralStatus.loading,
        clearError: true,
      ),
    );

    final result = await _repository.getReferralInfo();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ReferralStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (info) => emit(
        state.copyWith(
          status: ReferralStatus.success,
          info: info,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> ensureLoaded() async {
    if (state.info != null || state.isLoading) return;
    await load();
  }

  void reset() {
    emit(const ReferralState());
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
