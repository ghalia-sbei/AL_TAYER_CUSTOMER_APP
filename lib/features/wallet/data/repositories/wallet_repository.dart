import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/wallet/data/models/responses/wallet_model.dart';
import 'package:al_tayer_customer_app/features/wallet/data/models/responses/wallet_transaction_model.dart';
import 'package:dartz/dartz.dart';

abstract class WalletRepository {
  Future<Either<Failure, WalletModel>> getWallet();

  Future<Either<Failure, List<WalletTransactionModel>>> getTransactions({
    String? type,
    String? direction,
  });
}
