import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password/forget_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password_otp/forget_password_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/login/login_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/otp_verification/otp_verification_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up/sign_up_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up_profile/sign_up_profile_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/create_password_view.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/forget_password_otp_view.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/forget_password_view.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/login_view.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/otp_verification_view.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/reset_password_view.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/sign_up_profile_view.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/views/sign_up_view.dart';
import 'package:al_tayer_customer_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: RoutePaths.onboarding,
    routes: [
      GoRoute(
        path: RoutePaths.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingView(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<LoginCubit>(),
          child: const LoginView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.signUp,
        name: RouteNames.signUp,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<SignUpCubit>(),
          child: const SignUpView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.signUpOtp,
        name: RouteNames.signUpOtp,
        builder: (context, state) {
          final countryCode = state.uri.queryParameters['countryCode'] ?? '+963';
          final phoneNumber = state.uri.queryParameters['phoneNumber'] ?? '';

          return BlocProvider(
            create: (_) => getIt<OtpVerificationCubit>()
              ..initialize(
                countryCode: countryCode,
                phoneNumber: phoneNumber,
              ),
            child: const OtpVerificationView(),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.signUpProfile,
        name: RouteNames.signUpProfile,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<SignUpProfileCubit>(),
          child: const SignUpProfileView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.signUpPassword,
        name: RouteNames.signUpPassword,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<CreatePasswordCubit>(),
          child: const CreatePasswordView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.forgetPassword,
        name: RouteNames.forgetPassword,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ForgetPasswordCubit>(),
          child: const ForgetPasswordView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.forgetPasswordOtp,
        name: RouteNames.forgetPasswordOtp,
        builder: (context, state) {
          final countryCode = state.uri.queryParameters['countryCode'] ?? '+963';
          final phoneNumber = state.uri.queryParameters['phoneNumber'] ?? '';

          return BlocProvider(
            create: (_) => getIt<ForgetPasswordOtpCubit>()
              ..initialize(
                countryCode: countryCode,
                phoneNumber: phoneNumber,
              ),
            child: const ForgetPasswordOtpView(),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.resetPassword,
        name: RouteNames.resetPassword,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ResetPasswordCubit>(),
          child: const ResetPasswordView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) {
          return const Placeholder();
        },
      ),
    ],
  );
}
