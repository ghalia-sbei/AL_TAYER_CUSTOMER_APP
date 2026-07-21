class AuthUserModel {
  const AuthUserModel({
    required this.firstName,
    required this.lastName,
    required this.avatar,
    required this.referralCode,
    this.phoneNumber,
    this.email,
    this.gender,
    this.birthDate,
  });

  final String firstName;
  final String lastName;
  final String avatar;
  final String referralCode;
  final String? phoneNumber;
  final String? email;
  final int? gender;
  final String? birthDate;

  String get fullName {
    final parts = [
      firstName.trim(),
      lastName.trim(),
    ].where((part) => part.isNotEmpty);
    return parts.join(' ');
  }

  bool get hasAvatar => avatar.trim().isNotEmpty;

  String? get genderLabel {
    switch (gender) {
      case 1:
        return 'ذكر';
      case 2:
        return 'أنثى';
      default:
        return null;
    }
  }

  String? get birthDateDisplay {
    final raw = birthDate;
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      return raw;
    }

    final day = parsed.day.toString().padLeft(2, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    return '$day/$month/${parsed.year}';
  }

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      referralCode: json['referral_code'] as String? ?? '',
      phoneNumber: json['phone_number'] as String?,
      email: json['email'] as String?,
      gender: json['gender'] as int?,
      birthDate: json['birth_date'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        'avatar': avatar,
        'referral_code': referralCode,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (email != null) 'email': email,
        if (gender != null) 'gender': gender,
        if (birthDate != null) 'birth_date': birthDate,
      };

  AuthUserModel copyWith({
    String? firstName,
    String? lastName,
    String? avatar,
    String? referralCode,
    String? phoneNumber,
    String? email,
    int? gender,
    String? birthDate,
    bool clearPhoneNumber = false,
    bool clearEmail = false,
    bool clearAvatar = false,
    bool clearGender = false,
    bool clearBirthDate = false,
  }) {
    return AuthUserModel(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatar: clearAvatar ? '' : (avatar ?? this.avatar),
      referralCode: referralCode ?? this.referralCode,
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      email: clearEmail ? null : (email ?? this.email),
      gender: clearGender ? null : (gender ?? this.gender),
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
    );
  }

  AuthUserModel mergeProfile(AuthUserModel other) {
    return copyWith(
      firstName: other.firstName.isNotEmpty ? other.firstName : firstName,
      lastName: other.lastName.isNotEmpty ? other.lastName : lastName,
      avatar: other.avatar,
      referralCode:
          other.referralCode.isNotEmpty ? other.referralCode : referralCode,
      phoneNumber: other.phoneNumber ?? phoneNumber,
      email: other.email ?? email,
      gender: other.gender ?? gender,
      birthDate: other.birthDate ?? birthDate,
    );
  }
}
