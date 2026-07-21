enum PersonalInfoAction { none, update, deleteAvatar }

enum PersonalInfoStatus { initial, loading, success, failure }

class PersonalInfoState {
  const PersonalInfoState({
    this.status = PersonalInfoStatus.initial,
    this.isDeletingAvatar = false,
    this.completedAction = PersonalInfoAction.none,
    this.errorMessage,
  });

  final PersonalInfoStatus status;
  final bool isDeletingAvatar;
  final PersonalInfoAction completedAction;
  final String? errorMessage;

  bool get isLoading => status == PersonalInfoStatus.loading;

  PersonalInfoState copyWith({
    PersonalInfoStatus? status,
    bool? isDeletingAvatar,
    PersonalInfoAction? completedAction,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PersonalInfoState(
      status: status ?? this.status,
      isDeletingAvatar: isDeletingAvatar ?? this.isDeletingAvatar,
      completedAction: completedAction ?? this.completedAction,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
