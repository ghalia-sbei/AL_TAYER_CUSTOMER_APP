class SendOtpRequestModel {
  const SendOtpRequestModel({
    required this.phoneNumber,
    required this.termsAccepted,
  });

  final String phoneNumber;
  final bool termsAccepted;

  Map<String, dynamic> toJson() => {
    'phone_number': phoneNumber,
    'terms_accepted': termsAccepted,
  };
}
