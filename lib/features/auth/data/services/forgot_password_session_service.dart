class ForgotPasswordSessionService {
  String? phoneNumber;
  String? resetToken;

  void savePhoneSession(String phoneNumber) {
    this.phoneNumber = phoneNumber;
    resetToken = null;
  }

  void saveResetToken(String resetToken) {
    this.resetToken = resetToken;
  }

  void clear() {
    phoneNumber = null;
    resetToken = null;
  }
}
