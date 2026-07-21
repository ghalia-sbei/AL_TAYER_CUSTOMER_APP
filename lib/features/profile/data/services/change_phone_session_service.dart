class ChangePhoneSessionService {
  String? newPhoneNumber;

  void saveNewPhoneNumber(String phoneNumber) {
    newPhoneNumber = phoneNumber;
  }

  void clear() {
    newPhoneNumber = null;
  }
}
