import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/favorite_driver_model.dart';

enum MyFavoriteDriversStatus { initial, loading, success, failure }

enum MyFavoriteDriversAction { none, add }

class MyFavoriteDriversState {
  const MyFavoriteDriversState({
    this.status = MyFavoriteDriversStatus.initial,
    this.drivers = const [],
    this.selectedTagIndex = 0,
    this.action = MyFavoriteDriversAction.none,
    this.errorMessage,
    this.successMessage,
  });

  final MyFavoriteDriversStatus status;
  final List<FavoriteDriverModel> drivers;
  final int selectedTagIndex;
  final MyFavoriteDriversAction action;
  final String? errorMessage;
  final String? successMessage;

  bool get isLoading => status == MyFavoriteDriversStatus.loading;
  bool get isEmpty => drivers.isEmpty;
  bool get isAdding => action == MyFavoriteDriversAction.add;

  List<String> get filterTags {
    final types = <String>{};
    for (final driver in drivers) {
      final type = driver.vehicleType?.trim();
      if (type != null && type.isNotEmpty) {
        types.add(type);
      }
    }
    return ['الكل', ...types];
  }

  List<FavoriteDriverModel> get filteredDrivers {
    final tags = filterTags;
    if (selectedTagIndex <= 0 || selectedTagIndex >= tags.length) {
      return drivers;
    }
    final tag = tags[selectedTagIndex];
    return drivers
        .where((driver) => (driver.vehicleType ?? '').trim() == tag)
        .toList();
  }

  MyFavoriteDriversState copyWith({
    MyFavoriteDriversStatus? status,
    List<FavoriteDriverModel>? drivers,
    int? selectedTagIndex,
    MyFavoriteDriversAction? action,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return MyFavoriteDriversState(
      status: status ?? this.status,
      drivers: drivers ?? this.drivers,
      selectedTagIndex: selectedTagIndex ?? this.selectedTagIndex,
      action: action ?? this.action,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }
}
