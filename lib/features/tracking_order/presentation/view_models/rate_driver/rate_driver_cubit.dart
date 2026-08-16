import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/rate_driver_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/repositories/favorite_drivers_repository.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/rate_driver/rate_driver_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RateDriverCubit extends Cubit<RateDriverState> {
  RateDriverCubit(this._repository, {required this.driverId})
      : super(const RateDriverState());

  final FavoriteDriversRepository _repository;
  final int driverId;

  Future<void> loadTags() async {
    emit(
      state.copyWith(
        status: RateDriverStatus.loading,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.getRatingTags();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RateDriverStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (tags) => emit(
        state.copyWith(
          status: RateDriverStatus.ready,
          tags: tags,
          clearError: true,
        ),
      ),
    );
  }

  void setRating(int rating) {
    emit(state.copyWith(rating: rating.clamp(1, 5)));
  }

  void toggleTag(int tagId) {
    final next = Set<int>.from(state.selectedTagIds);
    if (next.contains(tagId)) {
      next.remove(tagId);
    } else {
      next.add(tagId);
    }
    emit(state.copyWith(selectedTagIds: next));
  }

  Future<void> submit({String? comment}) async {
    if (state.isSubmitting) return;

    emit(
      state.copyWith(
        status: RateDriverStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.rateDriver(
      driverId,
      RateDriverRequestModel(
        rating: state.rating,
        tagIds: state.selectedTagIds.toList()..sort(),
        comment: comment,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RateDriverStatus.ready,
          errorMessage: failure.message,
        ),
      ),
      (message) => emit(
        state.copyWith(
          status: RateDriverStatus.success,
          successMessage: message,
        ),
      ),
    );
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
