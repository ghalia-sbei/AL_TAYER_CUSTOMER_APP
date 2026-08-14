import 'package:al_tayer_customer_app/features/settings/data/models/responses/faq_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/repositories/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum FaqsStatus { initial, loading, success, failure }

class FaqsState {
  const FaqsState({
    this.status = FaqsStatus.initial,
    this.faqs = const [],
    this.errorMessage,
  });

  final FaqsStatus status;
  final List<FaqModel> faqs;
  final String? errorMessage;

  bool get isLoading => status == FaqsStatus.loading;
  bool get isEmpty => faqs.isEmpty;

  FaqsState copyWith({
    FaqsStatus? status,
    List<FaqModel>? faqs,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FaqsState(
      status: status ?? this.status,
      faqs: faqs ?? this.faqs,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class FaqsCubit extends Cubit<FaqsState> {
  FaqsCubit(this._repository) : super(const FaqsState());

  final SettingsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: FaqsStatus.loading, clearError: true));
    final result = await _repository.getFaqs();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: FaqsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (faqs) => emit(
        state.copyWith(
          status: FaqsStatus.success,
          faqs: faqs,
          clearError: true,
        ),
      ),
    );
  }
}
