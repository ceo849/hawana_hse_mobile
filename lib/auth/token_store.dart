import 'dart:html' as html;

class TokenStore {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  // ===== ACCESS TOKEN =====
  static String? get accessToken {
    return html.window.localStorage[_accessKey];
  }

  static void setAccessToken(String token) {
    html.window.localStorage[_accessKey] = token;
  }

  // ===== REFRESH TOKEN =====
  static String? get refreshToken {
    return html.window.localStorage[_refreshKey];
  }

  static void setRefreshToken(String token) {
    html.window.localStorage[_refreshKey] = token;
  }

  // ===== BACKWARD COMPATIBILITY =====
  static String? get token => accessToken;

  // ===== HELPERS =====
  static bool get hasToken {
    final t = accessToken;
    return t != null && t.isNotEmpty;
  }

  static void clear() {
    html.window.localStorage.remove(_accessKey);
    html.window.localStorage.remove(_refreshKey);
  }
}