import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/referral/data/models/responses/referral_info_model.dart';
import 'package:dartz/dartz.dart';

abstract class ReferralRepository {
  Future<Either<Failure, ReferralInfoModel>> getReferralInfo();
}
