class ApiEndpoints {
  ApiEndpoints._();

  static const String sendOtp = '/v1/customer/auth/signup/phone/send-otp';
  static const String verifyOtp = '/v1/customer/auth/signup/phone/verify-otp';
  static const String signUp = '/v1/customer/auth/signup';
  static const String validateReferralCode =
      '/v1/customer/auth/signup/referral/validate';
  static const String login = '/v1/customer/auth/login';
  static const String refresh = '/v1/customer/auth/refresh';
  static const String logout = '/v1/customer/auth/logout';
  static const String logoutAll = '/v1/customer/auth/logout/all';
  static const String forgotPasswordSendOtp =
      '/v1/customer/auth/password/forgot/send-otp';
  static const String forgotPasswordVerifyOtp =
      '/v1/customer/auth/password/forgot/verify-otp';
  static const String forgotPasswordReset =
      '/v1/customer/auth/password/forgot/reset';

  static const String customerProfile = '/v1/customer/profile';
  static const String customerProfileAvatar = '/v1/customer/profile/avatar';
  static const String emailSendOtp = '/v1/customer/auth/email/send-otp';
  static const String emailVerifyOtp = '/v1/customer/auth/email/verify-otp';
  static const String changePassword = '/v1/customer/auth/password/change';
  static const String changePhoneSendOtp =
      '/v1/customer/auth/phone/change/send-otp';
  static const String changePhoneVerifyOtp =
      '/v1/customer/auth/phone/change/verify-otp';

  static const String customerAddresses = '/v1/customer/addresses';
  static String customerAddress(int id) => '/v1/customer/addresses/$id';
  static String customerAddressDefault(int id) =>
      '/v1/customer/addresses/$id/default';

  static const String placesSearch = '/v1/customer/places/search';
  static String placeDetails(String placeId) =>
      '/v1/customer/places/$placeId';
  static const String placesReverseGeocode =
      '/v1/customer/places/reverse-geocode';

  static const String favoriteDrivers = '/v1/customer/favorite-drivers';
  static String favoriteDriver(int driverId) =>
      '/v1/customer/favorite-drivers/$driverId';
  static const String favoriteDriversByPhone =
      '/v1/customer/favorite-drivers/by-phone';
  static String customerDriver(int driverId) =>
      '/v1/customer/drivers/$driverId';
  static String customerDriverRatings(int driverId) =>
      '/v1/customer/drivers/$driverId/ratings';

  static const String customerReferral = '/v1/customer/referral';

  static const String customerWallet = '/v1/customer/wallet';
  static const String customerWalletTransactions =
      '/v1/customer/wallet/transactions';

  static const String customerCouponsMy = '/v1/customer/coupons/my';
  static const String customerCouponsRedeem = '/v1/customer/coupons/redeem';
}
