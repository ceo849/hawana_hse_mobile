import '../models/safety_report.dart';
import 'api_client.dart';

class SafetyReportsApi {
  final ApiClient client;

  const SafetyReportsApi(this.client);

  Future<List<SafetyReport>> getReports() async {
    final data = await client.get('/safety-reports');

    final List list = data is List ? data : data['data'];

    return list.map((e) => SafetyReport.fromJson(e)).toList();
  }

  Future<void> createReport({
    required String title,
    required String description,
    required String status,
  }) async {
    await client.post(
      '/safety-reports',
      {
        'title': title,
        'description': description,
        'status': status,
      },
    );
  }
}