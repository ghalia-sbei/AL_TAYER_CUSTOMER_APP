class SignUpSessionService {
  String? phoneNumber;
  bool termsAccepted = false;

  String firstName = '';
  String lastName = '';
  String email = '';
  String referralCode = '';
  String? profileImagePath;

  void savePhoneSession({
    required String phoneNumber,
    required bool termsAccepted,
  }) {
    this.phoneNumber = phoneNumber;
    this.termsAccepted = termsAccepted;
  }

  void saveProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String referralCode,
    String? profileImagePath,
  }) {
    this.firstName = firstName;
    this.lastName = lastName;
    this.email = email;
    this.referralCode = referralCode;
    this.profileImagePath = profileImagePath;
  }

  void clear() {
    phoneNumber = null;
    termsAccepted = false;
    firstName = '';
    lastName = '';
    email = '';
    referralCode = '';
    profileImagePath = null;
  }
}
