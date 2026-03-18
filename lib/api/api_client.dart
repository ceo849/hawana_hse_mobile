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
    final token = TokenStore.token;

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String path) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      _logRequest('GET', uri);

      final response = await http.get(
        uri,
        headers: _headers,
      );

      _logResponse('GET', uri, response);

      return _handleResponse(response);
    } catch (e, st) {
      _logException('GET', uri, e, st);
      throw Exception('GET failed: $e');
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      _logRequest('POST', uri, body: body);

      final response = await http.post(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      _logResponse('POST', uri, response);

      return _handleResponse(response);
    } catch (e, st) {
      _logException('POST', uri, e, st, body: body);
      throw Exception('POST failed: $e');
    }
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      _logRequest('PUT', uri, body: body);

      final response = await http.put(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      _logResponse('PUT', uri, response);

      return _handleResponse(response);
    } catch (e, st) {
      _logException('PUT', uri, e, st, body: body);
      throw Exception('PUT failed: $e');
    }
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      _logRequest('PATCH', uri, body: body);

      final response = await http.patch(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      _logResponse('PATCH', uri, response);

      return _handleResponse(response);
    } catch (e, st) {
      _logException('PATCH', uri, e, st, body: body);
      throw Exception('PATCH failed: $e');
    }
  }

  Future<dynamic> delete(String path) async {
    final uri = Uri.parse('$baseUrl$path');

    try {
      _logRequest('DELETE', uri);

      final response = await http.delete(
        uri,
        headers: _headers,
      );

      _logResponse('DELETE', uri, response);

      return _handleResponse(response);
    } catch (e, st) {
      _logException('DELETE', uri, e, st);
      throw Exception('DELETE failed: $e');
    }
  }

  dynamic _handleResponse(http.Response response) {
    final decodedBody = _decodeJsonSafely(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return _normalizeSuccess(decodedBody);
    }

    if (response.statusCode == 401) {
      TokenStore.clear();
      throw Exception(_extractErrorMessage(
        decodedBody,
        fallback: 'Unauthorized: please login again',
      ));
    }

    if (response.statusCode == 403) {
      throw Exception(_extractErrorMessage(
        decodedBody,
        fallback: 'Forbidden: you do not have permission',
      ));
    }

    if (response.statusCode >= 500) {
      throw Exception(_extractErrorMessage(
        decodedBody,
        fallback: 'Server error: please try again later',
      ));
    }

    throw Exception(_extractErrorMessage(
      decodedBody,
      fallback: 'API Error ${response.statusCode}',
    ));
  }

  dynamic _decodeJsonSafely(String body) {
    if (body.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(body);
    } catch (_) {
      return {
        'error': 'Malformed JSON response',
        'raw': body,
      };
    }
  }

  dynamic _normalizeSuccess(dynamic decodedBody) {
    if (decodedBody == null) {
      return {
        'data': null,
        'meta': null,
        'error': null,
      };
    }

    if (decodedBody is List) {
      return {
        'data': decodedBody,
        'meta': null,
        'error': null,
      };
    }

    if (decodedBody is Map<String, dynamic>) {
      final hasEnvelope = decodedBody.containsKey('data') ||
          decodedBody.containsKey('meta') ||
          decodedBody.containsKey('error');

      if (hasEnvelope) {
        return {
          'data': decodedBody['data'],
          'meta': decodedBody['meta'],
          'error': decodedBody['error'],
        };
      }

      return {
        'data': decodedBody,
        'meta': null,
        'error': null,
      };
    }

    return {
      'data': decodedBody,
      'meta': null,
      'error': null,
    };
  }

  String _extractErrorMessage(
    dynamic decodedBody, {
    required String fallback,
  }) {
    if (decodedBody is Map<String, dynamic>) {
      final error = decodedBody['error'];
      final message = decodedBody['message'];

      if (message is String && message.trim().isNotEmpty) {
        return message;
      }

      if (message is List && message.isNotEmpty) {
        return message.join(', ');
      }

      if (error is String && error.trim().isNotEmpty) {
        return error;
      }
    }

    return fallback;
  }

  void _logRequest(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) {
    debugPrint('========== API REQUEST ==========');
    debugPrint('Method: $method');
    debugPrint('URL: $uri');
    debugPrint('Has Token: ${TokenStore.token != null && TokenStore.token!.isNotEmpty}');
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

  void _logException(
    String method,
    Uri uri,
    Object error,
    StackTrace st, {
    Map<String, dynamic>? body,
  }) {
    debugPrint('========== API EXCEPTION ========');
    debugPrint('Method: $method');
    debugPrint('URL: $uri');
    if (body != null) {
      debugPrint('Body: ${jsonEncode(body)}');
    }
    debugPrint('Error: $error');
    debugPrint('StackTrace: $st');
    debugPrint('================================');
  }
}