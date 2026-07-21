class ChangePhoneSendOtpRequestModel {
  const ChangePhoneSendOtpRequestModel({required this.newPhoneNumber});

  final String newPhoneNumber;

  Map<String, dynamic> toJson() => {
        'new_phone_number': newPhoneNumber,
      };
}
