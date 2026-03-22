import '../api/api_client.dart';
import '../config/api_config.dart';
import 'token_store.dart';

class AuthService {
  final ApiClient _client = ApiClient(baseUrl: ApiConfig.baseUrl);

  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      '/auth/login',
      {
        'email': email,
        'password': password,
      },
    );

    if (response is! Map<String, dynamic>) {
      throw Exception('Invalid login response');
    }

    final accessToken = response['access_token'];
    final refreshToken = response['refresh_token'];

    if (accessToken is! String || accessToken.isEmpty) {
      throw Exception('Invalid access token in login response');
    }

    if (refreshToken is! String || refreshToken.isEmpty) {
      throw Exception('Invalid refresh token in login response');
    }

    TokenStore.setAccessToken(accessToken);
    TokenStore.setRefreshToken(refreshToken);

    return accessToken;
  }

  Future<bool> restoreSession() async {
    final accessToken = TokenStore.accessToken;
    final refreshToken = TokenStore.refreshToken;

    if ((accessToken == null || accessToken.isEmpty) &&
        (refreshToken == null || refreshToken.isEmpty)) {
      return false;
    }

    try {
      await _client.get('/safety-reports?page=1&limit=1');
      return true;
    } catch (_) {
      TokenStore.clear();
      return false;
    }
  }

  void logout() {
    TokenStore.clear();
  }
}