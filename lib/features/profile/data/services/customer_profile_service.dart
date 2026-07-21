import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

/// Loads the customer profile once per session and keeps it in [AuthSessionService].
class CustomerProfileService extends ChangeNotifier {
  CustomerProfileService(this._profileRepository);

  final ProfileRepository _profileRepository;

  bool _hasLoadedProfile = false;
  bool _isLoading = false;
  Future<Either<Failure, void>>? _ongoingLoad;
  Failure? _lastFailure;

  bool get hasLoadedProfile => _hasLoadedProfile;
  bool get isLoading => _isLoading;
  Failure? get lastFailure => _lastFailure;

  Future<Either<Failure, void>> ensureProfileLoaded({bool force = false}) {
    if (!force && _hasLoadedProfile) {
      return Future<Either<Failure, void>>.value(const Right(null));
    }

    if (_ongoingLoad != null) {
      return _ongoingLoad!;
    }

    _ongoingLoad = _loadProfile();
    return _ongoingLoad!;
  }

  Future<Either<Failure, void>> _loadProfile() async {
    _isLoading = true;
    _lastFailure = null;
    notifyListeners();

    final result = await _profileRepository.getProfile();

    result.fold(
      (failure) => _lastFailure = failure,
      (_) => _hasLoadedProfile = true,
    );

    _isLoading = false;
    _ongoingLoad = null;
    notifyListeners();

    return result.map((_) {});
  }

  void markProfileLoaded() {
    _hasLoadedProfile = true;
  }

  void reset() {
    _hasLoadedProfile = false;
    _isLoading = false;
    _ongoingLoad = null;
    _lastFailure = null;
    notifyListeners();
  }
}
