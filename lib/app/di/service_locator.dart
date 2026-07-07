import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password/forget_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password_otp/forget_password_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/login/login_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/otp_verification/otp_verification_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up/sign_up_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up_profile/sign_up_profile_cubit.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  getIt
    ..registerLazySingleton(DioClient.new)
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(getIt<AuthRemoteDataSource>()),
    )
    ..registerFactory(() => LoginCubit(getIt<AuthRepository>()))
    ..registerFactory(() => SignUpCubit(getIt<AuthRepository>()))
    ..registerFactory(() => OtpVerificationCubit(getIt<AuthRepository>()))
    ..registerFactory(() => SignUpProfileCubit(getIt<AuthRepository>()))
    ..registerFactory(() => CreatePasswordCubit(getIt<AuthRepository>()))
    ..registerFactory(() => ForgetPasswordCubit(getIt<AuthRepository>()))
    ..registerFactory(() => ForgetPasswordOtpCubit(getIt<AuthRepository>()))
    ..registerFactory(() => ResetPasswordCubit(getIt<AuthRepository>()));
}
