import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_details_model.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/driver_rating_item_model.dart';

enum DriverDetailsStatus { initial, loading, success, failure }

enum DriverDetailsAction { none, remove }

class DriverDetailsState {
  const DriverDetailsState({
    this.status = DriverDetailsStatus.initial,
    this.details,
    this.ratings = const [],
    this.action = DriverDetailsAction.none,
    this.errorMessage,
    this.successMessage,
    this.removed = false,
  });

  final DriverDetailsStatus status;
  final DriverDetailsModel? details;
  final List<DriverRatingItemModel> ratings;
  final DriverDetailsAction action;
  final String? errorMessage;
  final String? successMessage;
  final bool removed;

  bool get isLoading => status == DriverDetailsStatus.loading;
  bool get isRemoving => action == DriverDetailsAction.remove;

  DriverDetailsState copyWith({
    DriverDetailsStatus? status,
    DriverDetailsModel? details,
    List<DriverRatingItemModel>? ratings,
    DriverDetailsAction? action,
    String? errorMessage,
    String? successMessage,
    bool? removed,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return DriverDetailsState(
      status: status ?? this.status,
      details: details ?? this.details,
      ratings: ratings ?? this.ratings,
      action: action ?? this.action,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
      removed: removed ?? this.removed,
    );
  }
}
