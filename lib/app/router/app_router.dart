import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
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
import 'package:al_tayer_customer_app/features/home/presentation/views/home_view.dart';
import 'package:al_tayer_customer_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/change_password_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/change_phone_number_otp_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/change_phone_number_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/personal_info_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/profile_create_password_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/profile_forget_password_otp_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/profile_forget_password_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/profile_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/set_email_otp_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/views/set_email_view.dart';
import 'package:al_tayer_customer_app/features/home/presentation/views/vehicles_guide_view.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/views/add_location_view.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/views/my_locations_view.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/models/mtn_cash_pay_args.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/views/mtn_cash_otp_view.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/views/mtn_cash_pay_view.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/views/my_wallet_view.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/views/top_up_view.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/views/my_coupons_view.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/views/my_favorite_drivers_view.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/views/driver_details_view.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/models/driver_details_args.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/views/referral_code_view.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/views/notifications_view.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_password/change_password_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone/change_phone_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone_otp/change_phone_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/personal_info/personal_info_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email/set_email_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email_otp/set_email_otp_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static final AuthSessionService _authSession = getIt<AuthSessionService>();
  static const bool _devStartFromHome = true;

  static bool _isAuthRoute(String location) {
    return location == RoutePaths.login ||
        location == RoutePaths.signUp ||
        location == RoutePaths.forgetPassword ||
        location == RoutePaths.onboarding;
  }

  static final GoRouter router = GoRouter(
    // Temporarily start from Home during development.
    initialLocation: _devStartFromHome ? RoutePaths.home : RoutePaths.login,
    refreshListenable: _authSession,
    redirect: (context, state) {
      final isAuthenticated = _authSession.isAuthenticated;
      final location = state.matchedLocation;

      if (_devStartFromHome) {
        // While designing Home, don't force auth redirects.
        return null;
      }

      if (!isAuthenticated && location == RoutePaths.home) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profile) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profilePersonalInfo) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profileChangePassword) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profileForgetPassword) {
        return RoutePaths.login;
      }

      if (!isAuthenticated &&
          location == RoutePaths.profileForgetPasswordOtp) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profileCreatePassword) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profileChangePhone) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profileChangePhoneOtp) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profileSetEmail) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.profileSetEmailOtp) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.vehiclesGuide) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.myLocations) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.addLocation) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.myWallet) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.walletTopUp) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.walletMtnCashPay) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.walletMtnCashOtp) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.myCoupons) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.myFavoriteDrivers) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.driverDetails) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.referralCode) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.notifications) {
        return RoutePaths.login;
      }

      if (isAuthenticated && _isAuthRoute(location)) {
        return RoutePaths.home;
      }

      return null;
    },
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
          final countryCode =
              state.uri.queryParameters['countryCode'] ?? '+963';
          final phoneNumber = state.uri.queryParameters['phoneNumber'] ?? '';

          return BlocProvider(
            create: (_) => getIt<OtpVerificationCubit>()
              ..initialize(countryCode: countryCode, phoneNumber: phoneNumber),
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
          final countryCode =
              state.uri.queryParameters['countryCode'] ?? '+963';
          final phoneNumber = state.uri.queryParameters['phoneNumber'] ?? '';

          return BlocProvider(
            create: (_) => getIt<ForgetPasswordOtpCubit>()
              ..initialize(countryCode: countryCode, phoneNumber: phoneNumber),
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
          return const HomeView();
        },
      ),
      GoRoute(
        path: RoutePaths.profile,
        name: RouteNames.profile,
        builder: (context, state) => const ProfileView(),
      ),
      GoRoute(
        path: RoutePaths.profilePersonalInfo,
        name: RouteNames.profilePersonalInfo,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<PersonalInfoCubit>(),
          child: const PersonalInfoView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileChangePassword,
        name: RouteNames.profileChangePassword,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ChangePasswordCubit>(),
          child: const ChangePasswordView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileForgetPassword,
        name: RouteNames.profileForgetPassword,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ForgetPasswordCubit>(),
          child: const ProfileForgetPasswordView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileForgetPasswordOtp,
        name: RouteNames.profileForgetPasswordOtp,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ForgetPasswordOtpCubit>()
            ..initialize(
              countryCode: '+963',
              phoneNumber: '',
            ),
          child: const ProfileForgetPasswordOtpView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileCreatePassword,
        name: RouteNames.profileCreatePassword,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ResetPasswordCubit>(),
          child: const ProfileCreatePasswordView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileChangePhone,
        name: RouteNames.profileChangePhone,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ChangePhoneCubit>(),
          child: const ChangePhoneNumberView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileChangePhoneOtp,
        name: RouteNames.profileChangePhoneOtp,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<ChangePhoneOtpCubit>()..initialize(),
          child: const ChangePhoneNumberOtpView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.profileSetEmail,
        name: RouteNames.profileSetEmail,
        builder: (context, state) {
          final isChange =
              state.uri.queryParameters['isChange']?.toLowerCase() == 'true';
          return BlocProvider(
            create: (_) => getIt<SetEmailCubit>(),
            child: SetEmailView(isChangeMode: isChange),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.profileSetEmailOtp,
        name: RouteNames.profileSetEmailOtp,
        builder: (context, state) {
          final isChange =
              state.uri.queryParameters['isChange']?.toLowerCase() == 'true';
          return BlocProvider(
            create: (_) => getIt<SetEmailOtpCubit>()..initialize(),
            child: SetEmailOtpView(isChangeMode: isChange),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.vehiclesGuide,
        name: RouteNames.vehiclesGuide,
        builder: (context, state) => const VehiclesGuideView(),
      ),
      GoRoute(
        path: RoutePaths.myLocations,
        name: RouteNames.myLocations,
        builder: (context, state) => const MyLocationsView(),
      ),
      GoRoute(
        path: RoutePaths.addLocation,
        name: RouteNames.addLocation,
        builder: (context, state) {
          final args = state.extra is LocationFormArgs
              ? state.extra! as LocationFormArgs
              : const LocationFormArgs();
          return AddLocationView(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.myWallet,
        name: RouteNames.myWallet,
        builder: (context, state) => const MyWalletView(),
      ),
      GoRoute(
        path: RoutePaths.walletTopUp,
        name: RouteNames.walletTopUp,
        builder: (context, state) => const TopUpView(),
      ),
      GoRoute(
        path: RoutePaths.walletMtnCashPay,
        name: RouteNames.walletMtnCashPay,
        builder: (context, state) {
          final args = state.extra is MtnCashPayArgs
              ? state.extra! as MtnCashPayArgs
              : const MtnCashPayArgs(amount: 0);
          return MtnCashPayView(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.walletMtnCashOtp,
        name: RouteNames.walletMtnCashOtp,
        builder: (context, state) {
          final args = state.extra is MtnCashPayArgs
              ? state.extra! as MtnCashPayArgs
              : const MtnCashPayArgs(amount: 0);
          return MtnCashOtpView(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.myCoupons,
        name: RouteNames.myCoupons,
        builder: (context, state) => const MyCouponsView(),
      ),
      GoRoute(
        path: RoutePaths.myFavoriteDrivers,
        name: RouteNames.myFavoriteDrivers,
        builder: (context, state) => const MyFavoriteDriversView(),
      ),
      GoRoute(
        path: RoutePaths.driverDetails,
        name: RouteNames.driverDetails,
        builder: (context, state) {
          final args = state.extra is DriverDetailsArgs
              ? state.extra! as DriverDetailsArgs
              : const DriverDetailsArgs(name: 'أحمد الهلالي');
          return DriverDetailsView(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.referralCode,
        name: RouteNames.referralCode,
        builder: (context, state) => const ReferralCodeView(),
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsView(),
      ),
    ],
  );
}
