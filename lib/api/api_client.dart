import 'dart:convert';

import 'package:http/http.dart' as http;

import '../auth/token_store.dart';

class ApiClient {
  final String baseUrl;

  const ApiClient({
    required this.baseUrl,
  });

  Map<String, String> get _headers {
    final token = TokenStore.token;

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String path) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (_) {
      throw Exception('Network error: unable to connect to server');
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (_) {
      throw Exception('Network error: unable to connect to server');
    }
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (_) {
      throw Exception('Network error: unable to connect to server');
    }
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (_) {
      throw Exception('Network error: unable to connect to server');
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$path'),
        headers: _headers,
      );

      return _handleResponse(response);
    } catch (_) {
      throw Exception('Network error: unable to connect to server');
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    if (response.statusCode == 401) {
      TokenStore.clear();
      throw Exception('Unauthorized: please login again');
    }

    if (response.statusCode == 403) {
      throw Exception('Forbidden: you do not have permission');
    }

    if (response.statusCode >= 500) {
      throw Exception('Server error: please try again later');
    }

    throw Exception('API Error ${response.statusCode}: ${response.body}');
  }
}