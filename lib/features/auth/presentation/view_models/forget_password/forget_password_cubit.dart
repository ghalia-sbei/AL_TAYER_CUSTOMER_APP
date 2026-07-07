import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password/forget_password_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ForgetPasswordCubit extends Cubit<ForgetPasswordState> {
  ForgetPasswordCubit(this._authRepository) : super(const ForgetPasswordState());

  // Reserved for upcoming forget-password API integration.
  // ignore: unused_field
  final AuthRepository _authRepository;

  void phoneNumberChanged(String value) {
    emit(state.copyWith(phoneNumber: value, clearError: true));
  }

  Future<void> submitPhone() async {
    // TODO: Call _authRepository.forgetPassword(
    //   ForgetPasswordRequestModel(
    //     countryCode: state.countryCode,
    //     phoneNumber: state.phoneNumber.trim(),
    //   ),
    // );
  }
}
