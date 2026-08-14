import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/network/api_error_parser.dart';
import 'package:al_tayer_customer_app/features/settings/data/datasources/settings_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/requests/create_support_ticket_request_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/contact_information_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/faq_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/terms_document_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/repositories/settings_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._remoteDataSource);

  final SettingsRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, TermsDocumentModel>> getSignupTerms() {
    return _run(() => _remoteDataSource.getSignupTerms());
  }

  @override
  Future<Either<Failure, TermsDocumentModel>> getUserTerms() {
    return _run(() => _remoteDataSource.getUserTerms());
  }

  @override
  Future<Either<Failure, List<FaqModel>>> getFaqs() {
    return _run(() => _remoteDataSource.getFaqs());
  }

  @override
  Future<Either<Failure, List<ContactInformationModel>>>
      getContactInformation() {
    return _run(() => _remoteDataSource.getContactInformation());
  }

  @override
  Future<Either<Failure, String>> createSupportTicket(
    CreateSupportTicketRequestModel request,
  ) {
    return _run(() => _remoteDataSource.createSupportTicket(request));
  }

  Future<Either<Failure, T>> _run<T>(Future<T> Function() request) async {
    try {
      return Right(await request());
    } on DioException catch (error) {
      return Left(_mapDioError(error));
    } catch (_) {
      return const Left(ServerFailure());
    }
  }

  Failure _mapDioError(DioException error) {
    final responseData = error.response?.data;
    final apiMessage = ApiErrorParser.extractMessage(responseData);
    final message = apiMessage ??
        (error.type == DioExceptionType.badResponse
            ? 'حدث خطأ غير متوقع'
            : error.message) ??
        'حدث خطأ غير متوقع';

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      if (kDebugMode && message.isNotEmpty) {
        return NetworkFailure('تعذر الاتصال بالخادم: $message');
      }
      return const NetworkFailure();
    }

    if (error.response?.statusCode == 422) {
      return ValidationFailure(message);
    }

    return ServerFailure(message);
  }
}
