import 'dart:html';

class TokenPersistence {
  static const String _key = 'hawana_access_token';

  static void save(String token) {
    window.localStorage[_key] = token;
  }

  static String? load() {
    return window.localStorage[_key];
  }

  static void clear() {
    window.localStorage.remove(_key);
  }
}