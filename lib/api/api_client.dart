import 'dart:convert';
import 'dart:math';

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

  String _generateRequestId() {
    final random = Random();
    return 'req_${DateTime.now().millisecondsSinceEpoch}_${random.nextInt(9999)}';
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
    final requestId = _generateRequestId();

    try {
      _logRequest(requestId, method, uri, body: body);

      final response = await _performRequest(
        method: method,
        uri: uri,
        body: body,
      );

      _logResponse(requestId, method, uri, response);

      if (response.statusCode == 401 && allowRefreshRetry) {
        return _handle401WithRefresh(
          method: method,
          path: path,
          body: body,
        );
      }

      return _handleResponse(requestId, method, uri, response);
    } catch (e) {
      _logError(requestId, method, uri, e);
      throw Exception('Network error — please try again');
    }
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

    final refreshResponse = await http.post(
      refreshUri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'refreshToken': refreshToken,
      }),
    );

    if (refreshResponse.statusCode != 200) {
      TokenStore.clear();
      throw Exception('Session expired');
    }

    final decoded =
        refreshResponse.body.isNotEmpty ? jsonDecode(refreshResponse.body) : null;

    final newAccessToken = decoded['access_token'];
    final newRefreshToken = decoded['refresh_token'];

    TokenStore.setAccessToken(newAccessToken);

    if (newRefreshToken != null) {
      TokenStore.setRefreshToken(newRefreshToken);
    }

    return _send(
      method: method,
      path: path,
      body: body,
      allowRefreshRetry: false,
    );
  }

  dynamic _handleResponse(
    String requestId,
    String method,
    Uri uri,
    http.Response response,
  ) {
    dynamic body;

    try {
      body = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (_) {
      body = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final error = {
      "requestId": requestId,
      "type": "API_ERROR",
      "method": method,
      "endpoint": uri.toString(),
      "status": response.statusCode,
      "body": response.body,
      "timestamp": DateTime.now().toIso8601String(),
    };

    debugPrint('ERROR_LOG: ${jsonEncode(error)}');

    if (response.statusCode == 401) {
      TokenStore.clear();
      throw Exception('Unauthorized');
    }

    if (response.statusCode == 403) {
      throw Exception('Forbidden');
    }

    if (response.statusCode >= 500) {
      throw Exception('Server error — please try again');
    }

    throw Exception('Request failed — please try again');
  }

  void _logRequest(
    String requestId,
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) {
    final log = {
      "requestId": requestId,
      "type": "REQUEST",
      "method": method,
      "url": uri.toString(),
      "body": body,
      "timestamp": DateTime.now().toIso8601String(),
    };

    debugPrint(jsonEncode(log));
  }

  void _logResponse(
    String requestId,
    String method,
    Uri uri,
    http.Response response,
  ) {
    final log = {
      "requestId": requestId,
      "type": "RESPONSE",
      "method": method,
      "url": uri.toString(),
      "status": response.statusCode,
      "timestamp": DateTime.now().toIso8601String(),
    };

    debugPrint(jsonEncode(log));
  }

  void _logError(
    String requestId,
    String method,
    Uri uri,
    Object error,
  ) {
    final log = {
      "requestId": requestId,
      "type": "NETWORK_ERROR",
      "method": method,
      "url": uri.toString(),
      "error": error.toString(),
      "timestamp": DateTime.now().toIso8601String(),
    };

    debugPrint(jsonEncode(log));
  }
}