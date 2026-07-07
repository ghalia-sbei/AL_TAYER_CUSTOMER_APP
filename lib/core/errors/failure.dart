abstract class Failure {
  const Failure(this.message);

  final String message;
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'حدث خطأ في الخادم']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'تحقق من اتصال الإنترنت']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
