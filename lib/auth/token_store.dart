class TokenStore {
  static String? _accessToken;

  static void setToken(String token) {
    _accessToken = token;
  }

  static String? get token => _accessToken;

  static bool get hasToken => _accessToken != null && _accessToken!.isNotEmpty;

  static void clear() {
    _accessToken = null;
  }
}