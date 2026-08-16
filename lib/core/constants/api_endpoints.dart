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

  static const String customerTerms = '/v1/customer/terms';
  static const String lookupsUserFaqs = '/v1/lookups/user/faqs';
  static const String lookupsUserTerms = '/v1/lookups/user/terms';
  static const String lookupsContactInformation =
      '/v1/lookups/contact-information';
  static const String supportTicketsCreate = '/v1/support/tickets/create';
  static const String lookupsNotifications = '/v1/lookups/notifications';
  static const String lookupsNotificationsUnreadCount =
      '/v1/lookups/notifications/unread-count';
  static String lookupsNotificationRead(int notificationId) =>
      '/v1/lookups/notifications/$notificationId/read';
  static const String authFcmToken = '/v1/auth/fcm-token';
  static const String authFcmTokenDisabled = '/v1/auth/fcm-token/disabled';

  // Place Order flow
  static const String lookupsVehicleTypes = '/v1/lookups/vehicle-types';
  static String lookupsVehicleTypeServices(int vehicleTypeId) =>
      '/v1/lookups/vehicle-types/$vehicleTypeId/services';
  static const String lookupsCargoCategories = '/v1/lookups/cargo-categories';
  static const String lookupsHandlingInstructions =
      '/v1/lookups/handling-instructions';
  static const String lookupsDeclaredValueBands =
      '/v1/lookups/declared-value-bands';
  static const String lookupsWeightBands = '/v1/lookups/weight-bands';
  static const String lookupsRatingTags = '/v1/lookups/rating-tags';
  static const String customerPricingEstimate =
      '/v1/customer/pricing/estimate';
  static const String customerCouponsValidate =
      '/v1/customer/coupons/validate';

  // Orders
  static const String customerOrders = '/v1/customer/orders';
  static String customerOrder(int id) => '/v1/customer/orders/$id';
  static String customerOrderCancel(int id) =>
      '/v1/customer/orders/$id/cancel';
  static String customerOrderTip(int id) => '/v1/customer/orders/$id/tip';
  static String customerOrderShipmentImage(int orderId, int imageId) =>
      '/v1/customer/orders/$orderId/shipment-images/$imageId';
  static const String lookupsCancellationReasons =
      '/v1/lookups/cancellation-reasons';
}
