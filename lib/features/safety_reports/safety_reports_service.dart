import 'safety_report.dart';
import 'safety_reports_api.dart';

class PaginatedSafetyReportsResult {
  final List<SafetyReport> reports;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const PaginatedSafetyReportsResult({
    required this.reports,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });
}

class SafetyReportsService {
  final SafetyReportsApi api;

  const SafetyReportsService(this.api);

  Future<PaginatedSafetyReportsResult> getReports({
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    return await api.getReports(
      page: page,
      limit: limit,
      status: status,
    );
  }

  Future<void> createReport({
    required String title,
    required String description,
    required String status,
  }) async {
    await api.createReport(
      title: title,
      description: description,
      status: status,
    );
  }
}