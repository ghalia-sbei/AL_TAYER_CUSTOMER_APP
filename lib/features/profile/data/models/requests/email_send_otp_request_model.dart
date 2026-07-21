class EmailSendOtpRequestModel {
  const EmailSendOtpRequestModel({required this.email});

  final String email;

  Map<String, dynamic> toJson() => {
        'email': email,
      };
}
