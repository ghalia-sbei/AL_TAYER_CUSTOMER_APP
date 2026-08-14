import 'package:al_tayer_customer_app/features/settings/data/models/requests/create_support_ticket_request_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/contact_information_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/repositories/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

enum SupportCenterStatus { initial, submitting, success, failure }

class SupportCenterState {
  const SupportCenterState({
    this.status = SupportCenterStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.whatsappValue,
    this.emailValue,
    this.isLoadingContacts = false,
  });

  final SupportCenterStatus status;
  final String? errorMessage;
  final String? successMessage;
  final String? whatsappValue;
  final String? emailValue;
  final bool isLoadingContacts;

  bool get isSubmitting => status == SupportCenterStatus.submitting;
  bool get hasWhatsapp => whatsappValue != null && whatsappValue!.isNotEmpty;
  bool get hasEmail => emailValue != null && emailValue!.isNotEmpty;

  SupportCenterState copyWith({
    SupportCenterStatus? status,
    String? errorMessage,
    String? successMessage,
    String? whatsappValue,
    String? emailValue,
    bool? isLoadingContacts,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SupportCenterState(
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage:
          clearSuccess ? null : successMessage ?? this.successMessage,
      whatsappValue: whatsappValue ?? this.whatsappValue,
      emailValue: emailValue ?? this.emailValue,
      isLoadingContacts: isLoadingContacts ?? this.isLoadingContacts,
    );
  }
}

class SupportCenterCubit extends Cubit<SupportCenterState> {
  SupportCenterCubit(this._repository) : super(const SupportCenterState());

  final SettingsRepository _repository;

  Future<void> loadContactInformation() async {
    emit(state.copyWith(isLoadingContacts: true, clearError: true));

    final result = await _repository.getContactInformation();
    result.fold(
      (_) => emit(state.copyWith(isLoadingContacts: false)),
      (contacts) {
        emit(
          state.copyWith(
            isLoadingContacts: false,
            whatsappValue: _firstValue(contacts, isWhatsapp: true),
            emailValue: _firstValue(contacts, isWhatsapp: false),
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> submit({
    required String ticketType,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    emit(
      state.copyWith(
        status: SupportCenterStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await _repository.createSupportTicket(
      CreateSupportTicketRequestModel(
        ticketType: ticketType,
        content: trimmed,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: SupportCenterStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (message) => emit(
        state.copyWith(
          status: SupportCenterStatus.success,
          successMessage: message,
        ),
      ),
    );
  }

  Future<void> openWhatsapp() async {
    final value = state.whatsappValue;
    if (value == null || value.isEmpty) {
      emit(
        state.copyWith(
          errorMessage: 'رقم واتساب الدعم غير متوفر حالياً.',
        ),
      );
      return;
    }

    final uri = _whatsappUri(value);
    if (uri == null) {
      emit(state.copyWith(errorMessage: 'تعذر فتح واتساب.'));
      return;
    }

    final launched = await _launch(uri);
    if (!launched) {
      emit(state.copyWith(errorMessage: 'تعذر فتح واتساب.'));
    }
  }

  Future<void> openEmail() async {
    final value = state.emailValue;
    if (value == null || value.isEmpty) {
      emit(
        state.copyWith(
          errorMessage: 'البريد الإلكتروني للدعم غير متوفر حالياً.',
        ),
      );
      return;
    }

    final uri = _emailUri(value);
    if (uri == null) {
      emit(state.copyWith(errorMessage: 'تعذر فتح تطبيق البريد.'));
      return;
    }

    final launched = await _launch(uri);
    if (!launched) {
      emit(state.copyWith(errorMessage: 'تعذر فتح تطبيق البريد.'));
    }
  }

  void clearMessages() {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  String? _firstValue(
    List<ContactInformationModel> contacts, {
    required bool isWhatsapp,
  }) {
    for (final contact in contacts) {
      if (isWhatsapp ? contact.isWhatsapp : contact.isEmail) {
        final value = contact.value.trim();
        if (value.isNotEmpty) return value;
      }
    }
    return null;
  }

  Future<bool> _launch(Uri uri) async {
    try {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Uri? _whatsappUri(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('whatsapp:')) {
      return Uri.tryParse(trimmed);
    }

    final digits = trimmed.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.isEmpty) return null;
    final phone = digits.startsWith('+') ? digits.substring(1) : digits;
    if (phone.isEmpty) return null;
    return Uri.parse('https://wa.me/$phone');
  }

  Uri? _emailUri(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.toLowerCase().startsWith('mailto:')) {
      return Uri.tryParse(trimmed);
    }

    return Uri(
      scheme: 'mailto',
      path: trimmed,
      queryParameters: const {'subject': 'طلب دعم - تطبيق الطاير'},
    );
  }
}
