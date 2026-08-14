import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/requests/create_support_ticket_request_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/contact_information_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/faq_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/terms_document_model.dart';
import 'package:dartz/dartz.dart';

abstract class SettingsRepository {
  Future<Either<Failure, TermsDocumentModel>> getSignupTerms();

  Future<Either<Failure, TermsDocumentModel>> getUserTerms();

  Future<Either<Failure, List<FaqModel>>> getFaqs();

  Future<Either<Failure, List<ContactInformationModel>>> getContactInformation();

  Future<Either<Failure, String>> createSupportTicket(
    CreateSupportTicketRequestModel request,
  );
}
