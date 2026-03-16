// lib/api/safety_reports_api.dart

import '../models/safety_report.dart';
import 'api_client.dart';

class SafetyReportsApi {
  final ApiClient client;

  SafetyReportsApi(this.client);

  Future<List<SafetyReport>> getReports() async {
    final data = await client.get('/v1/safety-reports');

    final List list = data is List ? data : data['data'];

    return list
        .map((e) => SafetyReport.fromJson(e))
        .toList();
  }
}