class CompleteSignUpRequestModel {
  const CompleteSignUpRequestModel({
    required this.firstName,
    required this.lastName,
    this.email,
    this.inviteCode,
    this.profileImagePath,
  });

  final String firstName;
  final String lastName;
  final String? email;
  final String? inviteCode;
  final String? profileImagePath;

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (inviteCode != null && inviteCode!.isNotEmpty)
          'invite_code': inviteCode,
        if (profileImagePath != null && profileImagePath!.isNotEmpty)
          'profile_image_path': profileImagePath,
      };
}
