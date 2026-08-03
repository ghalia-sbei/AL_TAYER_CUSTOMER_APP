import 'package:al_tayer_customer_app/core/utils/phone_number_utils.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/requests/add_favorite_driver_by_phone_request_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/repositories/favorite_drivers_repository.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/my_favorite_drivers/my_favorite_drivers_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyFavoriteDriversCubit extends Cubit<MyFavoriteDriversState> {
  MyFavoriteDriversCubit(this._repository)
      : super(const MyFavoriteDriversState());

  final FavoriteDriversRepository _repository;

  Future<void> loadDrivers() async {
    emit(
      state.copyWith(
        status: MyFavoriteDriversStatus.loading,
        clearError: true,
        clearSuccess: true,
        action: MyFavoriteDriversAction.none,
      ),
    );

    final result = await _repository.getFavoriteDrivers();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: MyFavoriteDriversStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (drivers) => emit(
        state.copyWith(
          status: MyFavoriteDriversStatus.success,
          drivers: drivers,
          selectedTagIndex: 0,
          clearError: true,
        ),
      ),
    );
  }

  void selectTag(int index) {
    emit(state.copyWith(selectedTagIndex: index));
  }

  Future<void> addDriverByPhone({
    required String countryCode,
    required String nationalNumber,
  }) async {
    final phoneNumber = PhoneNumberUtils.toE164(
      countryCode: countryCode,
      nationalNumber: nationalNumber,
    );

    emit(
      state.copyWith(
        action: MyFavoriteDriversAction.add,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.addFavoriteDriverByPhone(
      AddFavoriteDriverByPhoneRequestModel(phoneNumber: phoneNumber),
    );

    if (result.isLeft()) {
      emit(
        state.copyWith(
          action: MyFavoriteDriversAction.none,
          errorMessage: result.fold((l) => l.message, (_) => null),
        ),
      );
      return;
    }

    final message = result.getOrElse(() => 'تمت إضافة السائق إلى المفضلة.');
    emit(
      state.copyWith(
        action: MyFavoriteDriversAction.none,
        successMessage: message,
      ),
    );
    await loadDrivers();
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
