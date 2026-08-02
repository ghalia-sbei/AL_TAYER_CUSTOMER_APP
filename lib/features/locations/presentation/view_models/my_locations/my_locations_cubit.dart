import 'package:al_tayer_customer_app/features/locations/data/repositories/locations_repository.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/my_locations/my_locations_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyLocationsCubit extends Cubit<MyLocationsState> {
  MyLocationsCubit(this._repository) : super(const MyLocationsState());

  final LocationsRepository _repository;

  Future<void> loadAddresses() async {
    emit(
      state.copyWith(
        status: MyLocationsStatus.loading,
        clearError: true,
        clearSuccess: true,
        action: MyLocationsAction.none,
      ),
    );

    final result = await _repository.getAddresses();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: MyLocationsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (addresses) {
        final sorted = [...addresses]
          ..sort((a, b) {
            if (a.isDefault == b.isDefault) return 0;
            return a.isDefault ? -1 : 1;
          });
        emit(
          state.copyWith(
            status: MyLocationsStatus.success,
            addresses: sorted,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> deleteAddress(int id) async {
    emit(
      state.copyWith(
        action: MyLocationsAction.delete,
        actingAddressId: id,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.deleteAddress(id);
    if (result.isLeft()) {
      emit(
        state.copyWith(
          action: MyLocationsAction.none,
          clearActingId: true,
          errorMessage: result.fold((l) => l.message, (_) => null),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        action: MyLocationsAction.none,
        clearActingId: true,
        successMessage: 'تم حذف العنوان بنجاح.',
      ),
    );
    await loadAddresses();
  }

  Future<void> setDefaultAddress(int id) async {
    emit(
      state.copyWith(
        action: MyLocationsAction.setDefault,
        actingAddressId: id,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.setDefaultAddress(id);
    if (result.isLeft()) {
      emit(
        state.copyWith(
          action: MyLocationsAction.none,
          clearActingId: true,
          errorMessage: result.fold((l) => l.message, (_) => null),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        action: MyLocationsAction.none,
        clearActingId: true,
        successMessage: 'تم تعيين العنوان الافتراضي.',
      ),
    );
    await loadAddresses();
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
