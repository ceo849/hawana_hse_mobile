import 'token_persistence.dart';

class TokenStore {
  static String? _accessToken;

  static void setToken(String token) {
    _accessToken = token;
    TokenPersistence.save(token);
  }

  static String? get token {
    if (_accessToken != null) return _accessToken;

    final stored = TokenPersistence.load();
    if (stored != null && stored.isNotEmpty) {
      _accessToken = stored;
    }

    return _accessToken;
  }

  static bool get hasToken {
    final t = token;
    return t != null && t.isNotEmpty;
  }

  static void clear() {
    _accessToken = null;
    TokenPersistence.clear();
  }
}