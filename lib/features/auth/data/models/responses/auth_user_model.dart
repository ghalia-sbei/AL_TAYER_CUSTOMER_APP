class AuthUserModel {
  const AuthUserModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.avatar,
    required this.referralCode,
    this.phoneNumber,
    this.email,
    this.isEmailVerified,
    this.gender,
    this.birthDate,
    this.profileLastUpdated,
    this.passwordLastUpdated,
  });

  /// Numeric customer id used for Reverb `private-App.Models.User.{id}`.
  /// Returned on login as `user.id` and persisted in the local session.
  final int? id;
  final String firstName;
  final String lastName;
  final String avatar;
  final String referralCode;
  final String? phoneNumber;
  final String? email;
  final bool? isEmailVerified;
  final int? gender;
  final String? birthDate;
  final String? profileLastUpdated;
  final String? passwordLastUpdated;

  String get fullName {
    final parts = [
      firstName.trim(),
      lastName.trim(),
    ].where((part) => part.isNotEmpty);
    return parts.join(' ');
  }

  bool get hasAvatar => avatar.trim().isNotEmpty;

  bool get hasEmail => email != null && email!.trim().isNotEmpty;

  /// True when an email exists and the API reports it as unverified.
  bool get showEmailUnverifiedWarning =>
      hasEmail && isEmailVerified == false;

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

  /// Formats [birthDate] for UI (`dd/MM/yyyy`).
  ///
  /// ISO timestamps from the API (e.g. `2004-10-21T22:00:00.000000Z`) are
  /// converted to local time so calendar days are not shifted by timezone.
  String? get birthDateDisplay => _formatDateDisplay(birthDate);

  String? get profileLastUpdatedDisplay {
    final formatted = _formatDateDisplay(profileLastUpdated);
    if (formatted == null) {
      return null;
    }
    return 'آخر تعديل: $formatted';
  }

  String? get passwordLastUpdatedDisplay {
    final formatted = _formatDateDisplay(passwordLastUpdated);
    if (formatted == null) {
      return null;
    }
    return 'آخر تعديل: $formatted';
  }

  static String? _formatDateDisplay(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      return raw;
    }

    final local = parsed.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: _parseId(json['id']),
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      referralCode: json['referral_code'] as String? ?? '',
      phoneNumber: json['phone_number'] as String?,
      email: json['email'] as String?,
      isEmailVerified: _parseBool(json['is_email_verified']),
      gender: _parseGender(json['gender']),
      birthDate: json['birth_date'] as String?,
      profileLastUpdated: json['profile_last_updated'] as String?,
      passwordLastUpdated: json['password_last_updated'] as String?,
    );
  }

  static int? _parseId(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == '0') {
        return false;
      }
    }
    return null;
  }

  static int? _parseGender(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'avatar': avatar,
        'referral_code': referralCode,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (email != null) 'email': email,
        if (isEmailVerified != null) 'is_email_verified': isEmailVerified,
        if (gender != null) 'gender': gender,
        if (birthDate != null) 'birth_date': birthDate,
        if (profileLastUpdated != null)
          'profile_last_updated': profileLastUpdated,
        if (passwordLastUpdated != null)
          'password_last_updated': passwordLastUpdated,
      };

  AuthUserModel copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? avatar,
    String? referralCode,
    String? phoneNumber,
    String? email,
    bool? isEmailVerified,
    int? gender,
    String? birthDate,
    String? profileLastUpdated,
    String? passwordLastUpdated,
    bool clearId = false,
    bool clearPhoneNumber = false,
    bool clearEmail = false,
    bool clearIsEmailVerified = false,
    bool clearAvatar = false,
    bool clearGender = false,
    bool clearBirthDate = false,
    bool clearProfileLastUpdated = false,
    bool clearPasswordLastUpdated = false,
  }) {
    return AuthUserModel(
      id: clearId ? null : (id ?? this.id),
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatar: clearAvatar ? '' : (avatar ?? this.avatar),
      referralCode: referralCode ?? this.referralCode,
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      email: clearEmail ? null : (email ?? this.email),
      isEmailVerified: clearIsEmailVerified
          ? null
          : (isEmailVerified ?? this.isEmailVerified),
      gender: clearGender ? null : (gender ?? this.gender),
      birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
      profileLastUpdated: clearProfileLastUpdated
          ? null
          : (profileLastUpdated ?? this.profileLastUpdated),
      passwordLastUpdated: clearPasswordLastUpdated
          ? null
          : (passwordLastUpdated ?? this.passwordLastUpdated),
    );
  }

  /// Merges a (possibly partial) profile payload into this user.
  ///
  /// Update/delete avatar responses omit `gender`, `birth_date`, `email`, and
  /// `phone_number`; those are preserved from the current session. An empty
  /// [other.avatar] clears the avatar (API returns `null` after delete).
  AuthUserModel mergeProfile(AuthUserModel other) {
    return copyWith(
      id: other.id ?? id,
      firstName: other.firstName.isNotEmpty ? other.firstName : firstName,
      lastName: other.lastName.isNotEmpty ? other.lastName : lastName,
      avatar: other.avatar,
      referralCode:
          other.referralCode.isNotEmpty ? other.referralCode : referralCode,
      phoneNumber: other.phoneNumber ?? phoneNumber,
      email: other.email ?? email,
      isEmailVerified: other.isEmailVerified ?? isEmailVerified,
      gender: other.gender ?? gender,
      birthDate: other.birthDate ?? birthDate,
      profileLastUpdated: other.profileLastUpdated ?? profileLastUpdated,
      passwordLastUpdated: other.passwordLastUpdated ?? passwordLastUpdated,
    );
  }
}
