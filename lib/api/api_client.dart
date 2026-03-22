import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../auth/token_store.dart';

class ApiClient {
  final String baseUrl;

  const ApiClient({
    required this.baseUrl,
  });

  Map<String, String> get _headers {
    final token = TokenStore.accessToken;

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String path) async {
    return _send(method: 'GET', path: path);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    return _send(method: 'POST', path: path, body: body);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    return _send(method: 'PUT', path: path, body: body);
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    return _send(method: 'PATCH', path: path, body: body);
  }

  Future<dynamic> delete(String path) async {
    return _send(method: 'DELETE', path: path);
  }

  Future<dynamic> _send({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    bool allowRefreshRetry = true,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    _logRequest(method, uri, body: body);

    final response = await _performRequest(
      method: method,
      uri: uri,
      body: body,
    );

    _logResponse(method, uri, response);

    if (response.statusCode == 401 && allowRefreshRetry) {
      return _handle401WithRefresh(
        method: method,
        path: path,
        body: body,
      );
    }

    return _handleResponse(response);
  }

  Future<http.Response> _performRequest({
    required String method,
    required Uri uri,
    Map<String, dynamic>? body,
  }) async {
    switch (method) {
      case 'GET':
        return http.get(uri, headers: _headers);

      case 'POST':
        return http.post(
          uri,
          headers: _headers,
          body: jsonEncode(body ?? {}),
        );

      case 'PUT':
        return http.put(
          uri,
          headers: _headers,
          body: jsonEncode(body ?? {}),
        );

      case 'PATCH':
        return http.patch(
          uri,
          headers: _headers,
          body: jsonEncode(body ?? {}),
        );

      case 'DELETE':
        return http.delete(uri, headers: _headers);

      default:
        throw Exception('Unsupported method: $method');
    }
  }

  Future<dynamic> _handle401WithRefresh({
    required String method,
    required String path,
    Map<String, dynamic>? body,
  }) async {
    final refreshToken = TokenStore.refreshToken;

    if (refreshToken == null || refreshToken.isEmpty) {
      TokenStore.clear();
      throw Exception('Session expired');
    }

    final refreshUri = Uri.parse('$baseUrl/auth/refresh');

    debugPrint('========== AUTH REFRESH REQUEST ==========');
    debugPrint('URL: $refreshUri');
    debugPrint('Has Refresh Token: true');
    debugPrint('==========================================');

    final refreshResponse = await http.post(
      refreshUri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'refreshToken': refreshToken,
      }),
    );

    debugPrint('========== AUTH REFRESH RESPONSE =========');
    debugPrint('Status: ${refreshResponse.statusCode}');
    debugPrint('Body: ${refreshResponse.body}');
    debugPrint('==========================================');

    if (refreshResponse.statusCode != 200) {
      TokenStore.clear();
      throw Exception('Session expired');
    }

    final decoded =
        refreshResponse.body.isNotEmpty ? jsonDecode(refreshResponse.body) : null;

    if (decoded is! Map<String, dynamic>) {
      TokenStore.clear();
      throw Exception('Invalid refresh response');
    }

    final newAccessToken = decoded['access_token'];
    final newRefreshToken = decoded['refresh_token'];

    if (newAccessToken is! String || newAccessToken.isEmpty) {
      TokenStore.clear();
      throw Exception('Invalid refresh response');
    }

    TokenStore.setAccessToken(newAccessToken);

    if (newRefreshToken is String && newRefreshToken.isNotEmpty) {
      TokenStore.setRefreshToken(newRefreshToken);
    }

    debugPrint('========== AUTH REFRESH RETRY ============');
    debugPrint('Retrying original request: $method $path');
    debugPrint('==========================================');

    return _send(
      method: method,
      path: path,
      body: body,
      allowRefreshRetry: false,
    );
  }

  dynamic _handleResponse(http.Response response) {
    dynamic body;

    try {
      body = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (_) {
      body = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    if (response.statusCode == 401) {
      TokenStore.clear();
      throw Exception('Unauthorized');
    }

    if (response.statusCode == 403) {
      throw Exception('Forbidden');
    }

    if (response.statusCode >= 500) {
      throw Exception('Server error: ${response.body}');
    }

    throw Exception('API Error ${response.statusCode}: ${response.body}');
  }

  void _logRequest(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) {
    debugPrint('========== API REQUEST ==========');
    debugPrint('Method: $method');
    debugPrint('URL: $uri');
    debugPrint(
      'Has Access Token: ${TokenStore.accessToken != null && TokenStore.accessToken!.isNotEmpty}',
    );
    if (body != null) {
      debugPrint('Body: ${jsonEncode(body)}');
    }
    debugPrint('================================');
  }

  void _logResponse(
    String method,
    Uri uri,
    http.Response response,
  ) {
    debugPrint('========== API RESPONSE =========');
    debugPrint('Method: $method');
    debugPrint('URL: $uri');
    debugPrint('Status: ${response.statusCode}');
    debugPrint('Body: ${response.body}');
    debugPrint('================================');
  }
}