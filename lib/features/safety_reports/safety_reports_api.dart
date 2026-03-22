import 'safety_report.dart';
import '../../api/api_client.dart';
import 'safety_reports_service.dart';

class SafetyReportsApi {
  final ApiClient client;

  const SafetyReportsApi(this.client);

  Future<PaginatedSafetyReportsResult> getReports({
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    String url = '/safety-reports?page=$page&limit=$limit&sortBy=createdAt&sortOrder=desc';

    if (status != null && status.isNotEmpty) {
      url += '&status=$status';
    }

    final response = await client.get(url);

    final data = response['data'];
    final meta = response['meta'];

    final List list = data is List ? data : (data?['data'] ?? []);

    final reports = list.map((e) => SafetyReport.fromJson(e)).toList();

    return PaginatedSafetyReportsResult(
      reports: reports,
      page: meta['page'] ?? page,
      limit: meta['limit'] ?? limit,
      total: meta['total'] ?? reports.length,
      totalPages: meta['totalPages'] ?? 1,
    );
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
