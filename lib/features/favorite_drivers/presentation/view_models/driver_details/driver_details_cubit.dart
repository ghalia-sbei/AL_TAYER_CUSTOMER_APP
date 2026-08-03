import 'package:al_tayer_customer_app/features/favorite_drivers/data/repositories/favorite_drivers_repository.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/driver_details/driver_details_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DriverDetailsCubit extends Cubit<DriverDetailsState> {
  DriverDetailsCubit(this._repository, {required this.driverId})
      : super(const DriverDetailsState());

  final FavoriteDriversRepository _repository;
  final int driverId;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: DriverDetailsStatus.loading,
        clearError: true,
        clearSuccess: true,
        action: DriverDetailsAction.none,
        removed: false,
      ),
    );

    final detailsResult = await _repository.getDriverDetails(driverId);
    if (detailsResult.isLeft()) {
      emit(
        state.copyWith(
          status: DriverDetailsStatus.failure,
          errorMessage: detailsResult.fold((l) => l.message, (_) => null),
        ),
      );
      return;
    }

    final details = detailsResult.getOrElse(() => throw StateError('details'));
    final ratingsResult = await _repository.getDriverRatings(driverId);
    final ratings = ratingsResult.getOrElse(() => const []);

    emit(
      state.copyWith(
        status: DriverDetailsStatus.success,
        details: details,
        ratings: ratings,
        clearError: true,
      ),
    );

    if (ratingsResult.isLeft()) {
      emit(
        state.copyWith(
          errorMessage: ratingsResult.fold((l) => l.message, (_) => null),
        ),
      );
    }
  }

  Future<void> removeFavorite() async {
    emit(
      state.copyWith(
        action: DriverDetailsAction.remove,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.removeFavoriteDriver(driverId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          action: DriverDetailsAction.none,
          errorMessage: failure.message,
        ),
      ),
      (message) => emit(
        state.copyWith(
          action: DriverDetailsAction.none,
          successMessage: message,
          removed: true,
        ),
      ),
    );
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
