import 'package:al_tayer_customer_app/core/constants/api_config.dart';
import 'package:al_tayer_customer_app/core/network/dio_client.dart';
import 'package:al_tayer_customer_app/core/realtime/reverb_realtime_service.dart';
import 'package:al_tayer_customer_app/core/services/device_info_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository.dart';
import 'package:al_tayer_customer_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/forgot_password_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/sign_up_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password/forget_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password_otp/forget_password_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/login/login_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/otp_verification/otp_verification_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up/sign_up_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up_profile/sign_up_profile_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/change_phone_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/customer_profile_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/set_email_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_password/change_password_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone/change_phone_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone_otp/change_phone_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/personal_info/personal_info_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email/set_email_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email_otp/set_email_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/locations/data/datasources/locations_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/locations/data/repositories/locations_repository.dart';
import 'package:al_tayer_customer_app/features/locations/data/repositories/locations_repository_impl.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/add_location/add_location_cubit.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/my_locations/my_locations_cubit.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/datasources/favorite_drivers_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/repositories/favorite_drivers_repository.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/data/repositories/favorite_drivers_repository_impl.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/driver_details/driver_details_cubit.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/edit_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/edit_order/edit_order_cubit.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/rate_driver/rate_driver_cubit.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/view_models/tracking_order/tracking_order_cubit.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/view_models/my_favorite_drivers/my_favorite_drivers_cubit.dart';
import 'package:al_tayer_customer_app/features/referral/data/datasources/referral_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/referral/data/repositories/referral_repository.dart';
import 'package:al_tayer_customer_app/features/referral/data/repositories/referral_repository_impl.dart';
import 'package:al_tayer_customer_app/features/referral/presentation/view_models/referral/referral_cubit.dart';
import 'package:al_tayer_customer_app/features/wallet/data/datasources/wallet_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/wallet/data/repositories/wallet_repository.dart';
import 'package:al_tayer_customer_app/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/view_models/my_wallet/my_wallet_cubit.dart';
import 'package:al_tayer_customer_app/features/coupons/data/datasources/coupons_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/coupons/data/repositories/coupons_repository.dart';
import 'package:al_tayer_customer_app/features/coupons/data/repositories/coupons_repository_impl.dart';
import 'package:al_tayer_customer_app/features/coupons/presentation/view_models/my_coupons/my_coupons_cubit.dart';
import 'package:al_tayer_customer_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/notifications/data/repositories/notifications_repository.dart';
import 'package:al_tayer_customer_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/view_models/notification_settings/notification_settings_cubit.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/view_models/notifications/notifications_cubit.dart';
import 'package:al_tayer_customer_app/features/settings/data/datasources/settings_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/settings/data/repositories/settings_repository.dart';
import 'package:al_tayer_customer_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/faqs/faqs_cubit.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/support_center/support_center_cubit.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/terms_of_use/terms_of_use_cubit.dart';
import 'package:al_tayer_customer_app/core/services/push_notification_service.dart';
import 'package:al_tayer_customer_app/features/place_order/data/datasources/place_order_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/place_order/data/repositories/place_order_repository.dart';
import 'package:al_tayer_customer_app/features/place_order/data/repositories/place_order_repository_impl.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/view_models/place_order/place_order_cubit.dart';
import 'package:al_tayer_customer_app/features/orders/data/datasources/orders_remote_data_source.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository.dart';
import 'package:al_tayer_customer_app/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/view_models/my_orders/my_orders_cubit.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/view_models/order_detail/order_detail_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  const secureStorage = FlutterSecureStorage();

  getIt
    ..registerLazySingleton<FlutterSecureStorage>(() => secureStorage)
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(getIt<FlutterSecureStorage>()),
    )
    ..registerLazySingleton(
      () => DeviceInfoService(getIt<FlutterSecureStorage>()),
    )
    ..registerLazySingleton(
      () => AuthSessionService(getIt<AuthLocalDataSource>()),
    )
    ..registerLazySingleton(SignUpSessionService.new)
    ..registerLazySingleton(ForgotPasswordSessionService.new)
    ..registerLazySingleton(ChangePhoneSessionService.new)
    ..registerLazySingleton(SetEmailSessionService.new)
    ..registerLazySingleton(
      () => DioClient(
        localDataSource: getIt<AuthLocalDataSource>(),
        authSessionService: getIt<AuthSessionService>(),
        deviceInfoService: getIt<DeviceInfoService>(),
        baseUrl: ApiConfig.baseUrl,
      ),
    )
    ..registerLazySingleton(
      () => ReverbRealtimeService(getIt<AuthLocalDataSource>()),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<LocationsRemoteDataSource>(
      () => LocationsRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<LocationsRepository>(
      () => LocationsRepositoryImpl(getIt<LocationsRemoteDataSource>()),
    )
    ..registerLazySingleton<FavoriteDriversRemoteDataSource>(
      () => FavoriteDriversRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<FavoriteDriversRepository>(
      () => FavoriteDriversRepositoryImpl(
        getIt<FavoriteDriversRemoteDataSource>(),
      ),
    )
    ..registerLazySingleton<ReferralRemoteDataSource>(
      () => ReferralRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<ReferralRepository>(
      () => ReferralRepositoryImpl(getIt<ReferralRemoteDataSource>()),
    )
    ..registerLazySingleton<WalletRemoteDataSource>(
      () => WalletRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<WalletRepository>(
      () => WalletRepositoryImpl(getIt<WalletRemoteDataSource>()),
    )
    ..registerLazySingleton<CouponsRemoteDataSource>(
      () => CouponsRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<CouponsRepository>(
      () => CouponsRepositoryImpl(getIt<CouponsRemoteDataSource>()),
    )
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(getIt<NotificationsRemoteDataSource>()),
    )
    ..registerLazySingleton<SettingsRemoteDataSource>(
      () => SettingsRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(getIt<SettingsRemoteDataSource>()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(
        getIt<ProfileRemoteDataSource>(),
        getIt<AuthSessionService>(),
      ),
    )
    ..registerLazySingleton(
      () => CustomerProfileService(
        getIt<ProfileRepository>(),
      ),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        getIt<AuthRemoteDataSource>(),
        getIt<AuthSessionService>(),
        getIt<CustomerProfileService>(),
      ),
    )
    ..registerFactory(
      () => LoginCubit(
        getIt<AuthRepository>(),
        getIt<DeviceInfoService>(),
        PushNotificationService.instance,
        getIt<NotificationsRepository>(),
        getIt<FlutterSecureStorage>(),
      ),
    )
    ..registerFactory(
      () => SignUpCubit(
        getIt<AuthRepository>(),
        getIt<SignUpSessionService>(),
      ),
    )
    ..registerFactory(
      () => OtpVerificationCubit(
        getIt<AuthRepository>(),
        getIt<SignUpSessionService>(),
      ),
    )
    ..registerFactory(
      () => SignUpProfileCubit(
        getIt<AuthRepository>(),
        getIt<SignUpSessionService>(),
      ),
    )
    ..registerFactory(
      () => CreatePasswordCubit(
        getIt<AuthRepository>(),
        getIt<SignUpSessionService>(),
        getIt<DeviceInfoService>(),
        PushNotificationService.instance,
        getIt<NotificationsRepository>(),
        getIt<FlutterSecureStorage>(),
      ),
    )
    ..registerFactory(
      () => ForgetPasswordCubit(
        getIt<AuthRepository>(),
        getIt<ForgotPasswordSessionService>(),
      ),
    )
    ..registerFactory(
      () => ForgetPasswordOtpCubit(
        getIt<AuthRepository>(),
        getIt<ForgotPasswordSessionService>(),
      ),
    )
    ..registerFactory(
      () => ResetPasswordCubit(
        getIt<AuthRepository>(),
        getIt<ForgotPasswordSessionService>(),
      ),
    )
    ..registerFactory(() => PersonalInfoCubit(getIt<ProfileRepository>()))
    ..registerFactory(() => ChangePasswordCubit(getIt<ProfileRepository>()))
    ..registerFactory(
      () => ChangePhoneCubit(
        getIt<ProfileRepository>(),
        getIt<ChangePhoneSessionService>(),
      ),
    )
    ..registerFactory(
      () => ChangePhoneOtpCubit(
        getIt<ProfileRepository>(),
        getIt<ChangePhoneSessionService>(),
        getIt<AuthSessionService>(),
      ),
    )
    ..registerFactory(
      () => SetEmailCubit(
        getIt<ProfileRepository>(),
        getIt<SetEmailSessionService>(),
      ),
    )
    ..registerFactory(
      () => SetEmailOtpCubit(
        getIt<ProfileRepository>(),
        getIt<SetEmailSessionService>(),
        getIt<AuthSessionService>(),
      ),
    )
    ..registerFactory(() => MyLocationsCubit(getIt<LocationsRepository>()))
    ..registerFactoryParam<AddLocationCubit, LocationFormArgs?, void>(
      (args, _) => AddLocationCubit(
        getIt<LocationsRepository>(),
        args: args ?? const LocationFormArgs(),
      ),
    )
    ..registerFactory(
      () => MyFavoriteDriversCubit(getIt<FavoriteDriversRepository>()),
    )
    ..registerFactoryParam<DriverDetailsCubit, int, void>(
      (driverId, _) => DriverDetailsCubit(
        getIt<FavoriteDriversRepository>(),
        driverId: driverId,
      ),
    )
    ..registerFactoryParam<RateDriverCubit, int, void>(
      (driverId, _) => RateDriverCubit(
        getIt<FavoriteDriversRepository>(),
        driverId: driverId,
      ),
    )
    ..registerLazySingleton(() => ReferralCubit(getIt<ReferralRepository>()))
    ..registerFactory(() => MyWalletCubit(getIt<WalletRepository>()))
    ..registerFactory(() => MyCouponsCubit(getIt<CouponsRepository>()))
    ..registerLazySingleton(
      () => NotificationsCubit(getIt<NotificationsRepository>()),
    )
    ..registerFactory(
      () => NotificationSettingsCubit(
        getIt<NotificationsRepository>(),
        PushNotificationService.instance,
        getIt<DeviceInfoService>(),
        getIt<FlutterSecureStorage>(),
      ),
    )
    ..registerFactory(() => FaqsCubit(getIt<SettingsRepository>()))
    ..registerFactory(() => TermsOfUseCubit(getIt<SettingsRepository>()))
    ..registerFactory(() => SupportCenterCubit(getIt<SettingsRepository>()))
    ..registerLazySingleton<PlaceOrderRemoteDataSource>(
      () => PlaceOrderRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<PlaceOrderRepository>(
      () => PlaceOrderRepositoryImpl(getIt<PlaceOrderRemoteDataSource>()),
    )
    ..registerLazySingleton<OrdersRemoteDataSource>(
      () => OrdersRemoteDataSourceImpl(getIt<DioClient>()),
    )
    ..registerLazySingleton<OrdersRepository>(
      () => OrdersRepositoryImpl(getIt<OrdersRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => PlaceOrderCubit(
        getIt<PlaceOrderRepository>(),
        getIt<WalletRepository>(),
      ),
    )
    ..registerFactory(() => MyOrdersCubit(getIt<OrdersRepository>()))
    ..registerFactoryParam<OrderDetailCubit, int, void>(
      (orderId, _) => OrderDetailCubit(
        getIt<OrdersRepository>(),
        orderId: orderId,
      ),
    )
    ..registerFactoryParam<TrackingOrderCubit, TrackingOrderArgs, void>(
      (args, _) => TrackingOrderCubit(
        ordersRepository: getIt<OrdersRepository>(),
        authSessionService: getIt<AuthSessionService>(),
        customerProfileService: getIt<CustomerProfileService>(),
        reverbRealtimeService: getIt<ReverbRealtimeService>(),
        args: args,
      ),
    )
    ..registerFactoryParam<EditOrderCubit, EditOrderArgs, void>(
      (args, _) => EditOrderCubit(
        args: args,
        ordersRepository: getIt<OrdersRepository>(),
        placeOrderRepository: getIt<PlaceOrderRepository>(),
        authSessionService: getIt<AuthSessionService>(),
      ),
    );

  await getIt<AuthSessionService>().initialize();
}
