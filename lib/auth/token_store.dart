class TokenStore {
  static String? _token;

  static String? get token => _token;

  static bool get hasToken => _token != null && _token!.isNotEmpty;

  static void setToken(String token) {
    _token = token;
  }

  static void save(String token) {
    _token = token;
  }

  static void clear() {
    _token = null;
  }
}