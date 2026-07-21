class UpdateProfileRequestModel {
  const UpdateProfileRequestModel({
    required this.firstName,
    required this.lastName,
    this.avatarPath,
    this.gender,
    this.birthDate,
  });

  final String firstName;
  final String lastName;
  final String? avatarPath;
  final int? gender;
  final String? birthDate;

  bool get hasAvatarFile =>
      avatarPath != null && avatarPath!.trim().isNotEmpty;
}
