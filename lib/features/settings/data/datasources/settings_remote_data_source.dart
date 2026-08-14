import 'package:al_tayer_customer_app/core/constants/api_endpoints.dart';
import 'package:al_tayer_customer_app/core/network/api_response_model.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/requests/create_support_ticket_request_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/contact_information_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/faq_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/terms_document_model.dart';
import 'package:dio/dio.dart';

abstract class SettingsRemoteDataSource {
  Future<TermsDocumentModel> getSignupTerms();

  Future<TermsDocumentModel> getUserTerms();

  Future<List<FaqModel>> getFaqs();

  Future<List<ContactInformationModel>> getContactInformation();

  Future<String> createSupportTicket(CreateSupportTicketRequestModel request);
}

class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  SettingsRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  Dio get _dio => _dioClient.dio;

  @override
  Future<TermsDocumentModel> getSignupTerms() async {
    final response = await _dio.get(ApiEndpoints.customerTerms);
    return _parseTerms(response.data, ApiEndpoints.customerTerms);
  }

  @override
  Future<TermsDocumentModel> getUserTerms() async {
    final response = await _dio.get(ApiEndpoints.lookupsUserTerms);
    return _parseTerms(response.data, ApiEndpoints.lookupsUserTerms);
  }

  @override
  Future<List<FaqModel>> getFaqs() async {
    final response = await _dio.get(ApiEndpoints.lookupsUserFaqs);
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];
    final faqsRaw = raw is Map<String, dynamic> ? raw['faqs'] : null;
    if (faqsRaw is! List) return const [];

    final faqs = <FaqModel>[];
    for (final item in faqsRaw) {
      if (item is Map<String, dynamic>) {
        faqs.add(FaqModel.fromJson(item));
      } else if (item is Map) {
        faqs.add(FaqModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    faqs.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return faqs;
  }

  @override
  Future<List<ContactInformationModel>> getContactInformation() async {
    final response = await _dio.get(ApiEndpoints.lookupsContactInformation);
    final data = _ensureSuccessMap(response.data);
    final raw = data['data'];

    List? listRaw;
    if (raw is List) {
      listRaw = raw;
    } else if (raw is Map<String, dynamic>) {
      final nested = raw['contacts'] ?? raw['contact_information'] ?? raw['items'];
      if (nested is List) listRaw = nested;
    }
    if (listRaw == null) return const [];

    final contacts = <ContactInformationModel>[];
    for (final item in listRaw) {
      if (item is Map<String, dynamic>) {
        contacts.add(ContactInformationModel.fromJson(item));
      } else if (item is Map) {
        contacts.add(
          ContactInformationModel.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }
    contacts.sort((a, b) => a.orderNumber.compareTo(b.orderNumber));
    return contacts;
  }

  @override
  Future<String> createSupportTicket(
    CreateSupportTicketRequestModel request,
  ) async {
    final response = await _dio.post(
      ApiEndpoints.supportTicketsCreate,
      data: request.toJson(),
    );
    final parsed = ApiResponseModel<void>.fromJson(
      response.data as Map<String, dynamic>,
      fromJsonT: (_) {},
    );
    if (!parsed.success) {
      throw DioException(
        requestOptions: RequestOptions(
          path: ApiEndpoints.supportTicketsCreate,
        ),
        response: response,
        message: parsed.message,
      );
    }
    return parsed.message.isNotEmpty
        ? parsed.message
        : 'تم إنشاء تذكرة الدعم بنجاح.';
  }

  TermsDocumentModel _parseTerms(dynamic responseData, String path) {
    final parsed = ApiResponseModel<TermsDocumentModel>.fromJson(
      responseData as Map<String, dynamic>,
      fromJsonT: TermsDocumentModel.fromJson,
    );
    if (!parsed.success || parsed.data == null) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        message: parsed.message,
      );
    }
    return parsed.data!;
  }

  Map<String, dynamic> _ensureSuccessMap(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: 'استجابة غير صالحة من الخادم',
      );
    }
    if (data['success'] != true) {
      throw DioException(
        requestOptions: RequestOptions(path: ''),
        message: (data['message'] as String?) ?? 'حدث خطأ غير متوقع',
      );
    }
    return data;
  }
}
