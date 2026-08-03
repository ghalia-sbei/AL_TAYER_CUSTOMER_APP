class AddFavoriteDriverByPhoneRequestModel {
  const AddFavoriteDriverByPhoneRequestModel({required this.phoneNumber});

  final String phoneNumber;

  Map<String, dynamic> toJson() => {'phone_number': phoneNumber};
}
