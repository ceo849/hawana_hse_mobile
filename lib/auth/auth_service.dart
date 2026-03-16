import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_store.dart';

class AuthService {
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/v1/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Login failed: ${response.body}');
    }

    final data = jsonDecode(response.body);

    final accessToken = data['access_token'];

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Invalid login response');
    }

    TokenStore.setToken(accessToken);

    return accessToken;
  }

  void logout() {
    TokenStore.clear();
  }
}