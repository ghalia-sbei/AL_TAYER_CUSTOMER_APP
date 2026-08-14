import 'package:al_tayer_customer_app/features/settings/data/models/responses/terms_document_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/repositories/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum TermsOfUseStatus { initial, loading, success, failure }

class TermsOfUseState {
  const TermsOfUseState({
    this.status = TermsOfUseStatus.initial,
    this.terms,
    this.errorMessage,
  });

  final TermsOfUseStatus status;
  final TermsDocumentModel? terms;
  final String? errorMessage;

  bool get isLoading => status == TermsOfUseStatus.loading;
  bool get isEmpty => terms == null || terms!.isEmpty;

  TermsOfUseState copyWith({
    TermsOfUseStatus? status,
    TermsDocumentModel? terms,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TermsOfUseState(
      status: status ?? this.status,
      terms: terms ?? this.terms,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class TermsOfUseCubit extends Cubit<TermsOfUseState> {
  TermsOfUseCubit(this._repository) : super(const TermsOfUseState());

  final SettingsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: TermsOfUseStatus.loading, clearError: true));
    final result = await _repository.getUserTerms();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TermsOfUseStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (terms) => emit(
        state.copyWith(
          status: TermsOfUseStatus.success,
          terms: terms,
          clearError: true,
        ),
      ),
    );
  }
}
