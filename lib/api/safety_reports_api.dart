import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/safety_report.dart';

class SafetyReportsApi {
  final String baseUrl;
  final String accessToken;

  const SafetyReportsApi({
    required this.baseUrl,
    required this.accessToken,
  });

  Future<List<SafetyReport>> fetchReports() async {
    final uri = Uri.parse('$baseUrl/v1/safety-reports');

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load reports: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);

    final List<dynamic> list =
    decoded is List ? decoded : decoded['data'] ?? [];

    return list
        .map((item) => SafetyReport.fromJson(item))
        .toList();
  }
}