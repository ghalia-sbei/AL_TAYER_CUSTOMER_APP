class ForgetPasswordRequestModel {
  const ForgetPasswordRequestModel({
    required this.countryCode,
    required this.phoneNumber,
  });

  final String countryCode;
  final String phoneNumber;

  Map<String, dynamic> toJson() => {
        'country_code': countryCode,
        'phone_number': phoneNumber,
      };
}
