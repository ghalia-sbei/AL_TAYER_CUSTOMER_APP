import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/rating_tag_model.dart';

enum RateDriverStatus { initial, loading, ready, submitting, success, failure }

class RateDriverState {
  const RateDriverState({
    this.status = RateDriverStatus.initial,
    this.tags = const [],
    this.selectedTagIds = const {},
    this.rating = 4,
    this.errorMessage,
    this.successMessage,
  });

  final RateDriverStatus status;
  final List<RatingTagModel> tags;
  final Set<int> selectedTagIds;
  final int rating;
  final String? errorMessage;
  final String? successMessage;

  bool get isLoading => status == RateDriverStatus.loading;
  bool get isSubmitting => status == RateDriverStatus.submitting;

  RateDriverState copyWith({
    RateDriverStatus? status,
    List<RatingTagModel>? tags,
    Set<int>? selectedTagIds,
    int? rating,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return RateDriverState(
      status: status ?? this.status,
      tags: tags ?? this.tags,
      selectedTagIds: selectedTagIds ?? this.selectedTagIds,
      rating: rating ?? this.rating,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
    );
  }
}
