class SetEmailSessionService {
  String? email;

  void saveEmail(String value) {
    email = value;
  }

  void clear() {
    email = null;
  }
}
