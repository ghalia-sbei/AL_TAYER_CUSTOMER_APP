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
import 'package:al_tayer_customer_app/features/home/presentation/models/home_args.dart';
import 'package:al_tayer_customer_app/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:al_tayer_customer_app/features/splash/presentation/views/splash_view.dart';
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
import 'package:al_tayer_customer_app/features/locations/presentation/models/my_locations_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/select_location_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/views/add_location_view.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/views/my_locations_view.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/views/select_location_view.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/add_location/add_location_cubit.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/my_locations/my_locations_cubit.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/views/my_wallet_view.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/views/top_up_view.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/view_models/my_wallet/my_wallet_cubit.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/views/my_coupons_view.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/view_models/my_coupons/my_coupons_cubit.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/views/my_favorite_drivers_view.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/views/driver_details_view.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/models/driver_details_args.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/driver_details/driver_details_cubit.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/my_favorite_drivers/my_favorite_drivers_cubit.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/views/referral_code_view.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/view_models/referral/referral_cubit.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/views/notifications_view.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/view_models/notification_settings/notification_settings_cubit.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/view_models/notifications/notifications_cubit.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/views/my_orders_view.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/views/order_details_view.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/view_models/my_orders/my_orders_cubit.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/view_models/order_detail/order_detail_cubit.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/views/faqs_view.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/faqs/faqs_cubit.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/support_center/support_center_cubit.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/terms_of_use/terms_of_use_cubit.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/views/more_details_view.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/views/delivery_item_details_view.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/views/driver_notes_view.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/views/review_order_view.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/views/received_order_view.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/edit_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/rate_driver_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/rate_driver/rate_driver_cubit.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/views/edit_order_view.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/views/rate_driver_view.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/views/tracking_order_view.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/views/settings_view.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/views/support_center_view.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/views/terms_of_use_view.dart';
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

  /// TEMP: open Home directly to preview place-order + location screens.
  /// Set back to `false` (and restore splash initial route) before shipping.
  static const bool _tempStartAtHome = true;

  static final AuthSessionService _authSession = getIt<AuthSessionService>();

  static bool _isAuthRoute(String location) {
    return location == RoutePaths.login ||
        location == RoutePaths.signUp ||
        location == RoutePaths.forgetPassword ||
        location == RoutePaths.onboarding;
  }

  static final GoRouter router = GoRouter(
    initialLocation: _tempStartAtHome ? RoutePaths.home : RoutePaths.splash,
    refreshListenable: _authSession,
    redirect: (context, state) {
      // TEMP bypass while previewing place-order / location from Home.
      if (_tempStartAtHome) return null;

      final isAuthenticated = _authSession.isAuthenticated;
      final location = state.matchedLocation;

      if (location == RoutePaths.splash) {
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

      if (!isAuthenticated && location == RoutePaths.profileForgetPasswordOtp) {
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

      if (!isAuthenticated && location == RoutePaths.selectLocation) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.myWallet) {
        return RoutePaths.login;
      }

      if (!isAuthenticated && location == RoutePaths.walletTopUp) {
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
      if (!isAuthenticated && location == RoutePaths.myOrders) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location.startsWith(RoutePaths.orderDetails)) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.settings) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.supportCenter) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.termsOfUse) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.faqs) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.moreDetails) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.deliveryItemDetails) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.driverNotes) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.addCoupon) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.reviewOrder) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.receivedOrder) {
        return RoutePaths.login;
      }
      if (!isAuthenticated && location == RoutePaths.trackingOrder) {
        return RoutePaths.login;
      }

      if (isAuthenticated && _isAuthRoute(location)) {
        return RoutePaths.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashView(),
      ),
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
          final args = state.extra is HomeArgs
              ? state.extra! as HomeArgs
              : const HomeArgs();
          return HomeView(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.profile,
        name: RouteNames.profile,
        builder: (context, state) {
          final successMessage = state.extra is String
              ? state.extra! as String
              : null;
          return ProfileView(successSnackbarMessage: successMessage);
        },
        routes: [
          GoRoute(
            path: 'personal-info',
            name: RouteNames.profilePersonalInfo,
            builder: (context, state) => BlocProvider(
              create: (_) => getIt<PersonalInfoCubit>(),
              child: const PersonalInfoView(),
            ),
          ),
        ],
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
          create: (_) =>
              getIt<ForgetPasswordOtpCubit>()
                ..initialize(countryCode: '+963', phoneNumber: ''),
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
          final verifyExisting =
              state.uri.queryParameters['verifyExisting']?.toLowerCase() ==
              'true';
          return BlocProvider(
            create: (_) => getIt<SetEmailOtpCubit>()..initialize(),
            child: SetEmailOtpView(
              isChangeMode: isChange,
              verifyExisting: verifyExisting,
            ),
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
        builder: (context, state) {
          final args = state.extra is MyLocationsArgs
              ? state.extra! as MyLocationsArgs
              : const MyLocationsArgs();
          return BlocProvider(
            create: (_) => getIt<MyLocationsCubit>(),
            child: MyLocationsView(args: args),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.addLocation,
        name: RouteNames.addLocation,
        builder: (context, state) {
          final args = state.extra is LocationFormArgs
              ? state.extra! as LocationFormArgs
              : const LocationFormArgs();
          return BlocProvider(
            create: (_) => getIt<AddLocationCubit>(param1: args),
            child: AddLocationView(args: args),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.selectLocation,
        name: RouteNames.selectLocation,
        builder: (context, state) {
          final args = state.extra is SelectLocationArgs
              ? state.extra! as SelectLocationArgs
              : const SelectLocationArgs(searchHint: 'نقطة التعبئة');
          return SelectLocationView(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.myWallet,
        name: RouteNames.myWallet,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<MyWalletCubit>(),
          child: const MyWalletView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.walletTopUp,
        name: RouteNames.walletTopUp,
        builder: (context, state) => const TopUpView(),
      ),
      GoRoute(
        path: RoutePaths.myCoupons,
        name: RouteNames.myCoupons,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<MyCouponsCubit>(),
          child: const MyCouponsView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.myFavoriteDrivers,
        name: RouteNames.myFavoriteDrivers,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<MyFavoriteDriversCubit>(),
          child: const MyFavoriteDriversView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.driverDetails,
        name: RouteNames.driverDetails,
        builder: (context, state) {
          final args = state.extra is DriverDetailsArgs
              ? state.extra! as DriverDetailsArgs
              : const DriverDetailsArgs(driverId: 0);
          return BlocProvider(
            create: (_) => getIt<DriverDetailsCubit>(param1: args.driverId),
            child: DriverDetailsView(args: args),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.referralCode,
        name: RouteNames.referralCode,
        builder: (context, state) => BlocProvider.value(
          value: getIt<ReferralCubit>(),
          child: const ReferralCodeView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        builder: (context, state) => BlocProvider.value(
          value: getIt<NotificationsCubit>(),
          child: const NotificationsView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.myOrders,
        name: RouteNames.myOrders,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<MyOrdersCubit>(),
          child: const MyOrdersView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.orderDetails,
        name: RouteNames.orderDetails,
        builder: (context, state) {
          final orderId = state.extra is int ? state.extra! as int : 0;
          return BlocProvider(
            create: (_) => getIt<OrderDetailCubit>(param1: orderId),
            child: const OrderDetailsView(),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<NotificationSettingsCubit>()..load(),
          child: const SettingsView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.supportCenter,
        name: RouteNames.supportCenter,
        builder: (context, state) {
          final args = state.extra is SupportCenterArgs
              ? state.extra! as SupportCenterArgs
              : const SupportCenterArgs();
          return BlocProvider(
            create: (_) => getIt<SupportCenterCubit>(),
            child: SupportCenterView(args: args),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.termsOfUse,
        name: RouteNames.termsOfUse,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<TermsOfUseCubit>(),
          child: const TermsOfUseView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.faqs,
        name: RouteNames.faqs,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<FaqsCubit>(),
          child: const FaqsView(),
        ),
      ),
      GoRoute(
        path: RoutePaths.moreDetails,
        name: RouteNames.moreDetails,
        builder: (context, state) => const MoreDetailsView(),
      ),
      GoRoute(
        path: RoutePaths.deliveryItemDetails,
        name: RouteNames.deliveryItemDetails,
        builder: (context, state) => const DeliveryItemDetailsView(),
      ),
      GoRoute(
        path: RoutePaths.driverNotes,
        name: RouteNames.driverNotes,
        builder: (context, state) => const DriverNotesView(),
      ),
      GoRoute(
        path: RoutePaths.addCoupon,
        name: RouteNames.addCoupon,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<MyCouponsCubit>(),
          child: const MyCouponsView(mode: CouponsViewMode.addCoupon),
        ),
      ),
      GoRoute(
        path: RoutePaths.reviewOrder,
        name: RouteNames.reviewOrder,
        builder: (context, state) => const ReviewOrderView(),
      ),
      GoRoute(
        path: RoutePaths.receivedOrder,
        name: RouteNames.receivedOrder,
        builder: (context, state) => const ReceivedOrderView(),
      ),
      GoRoute(
        path: RoutePaths.trackingOrder,
        name: RouteNames.trackingOrder,
        builder: (context, state) {
          final args = state.extra is TrackingOrderArgs
              ? state.extra! as TrackingOrderArgs
              : const TrackingOrderArgs();
          return TrackingOrderView(args: args);
        },
      ),
      GoRoute(
        path: RoutePaths.rateDriver,
        name: RouteNames.rateDriver,
        builder: (context, state) {
          final args = state.extra is RateDriverArgs
              ? state.extra! as RateDriverArgs
              : const RateDriverArgs(driverId: 0);
          return BlocProvider(
            create: (_) => getIt<RateDriverCubit>(param1: args.driverId),
            child: RateDriverView(args: args),
          );
        },
      ),
      GoRoute(
        path: RoutePaths.editOrder,
        name: RouteNames.editOrder,
        builder: (context, state) {
          final args = state.extra is EditOrderArgs
              ? state.extra! as EditOrderArgs
              : const EditOrderArgs(orderId: 0);
          return EditOrderView(args: args);
        },
      ),
    ],
  );
}
