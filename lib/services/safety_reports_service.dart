import '../api/safety_reports_api.dart';
import '../models/safety_report.dart';

class SafetyReportsService {
  final SafetyReportsApi api;

  const SafetyReportsService(this.api);

  Future<List<SafetyReport>> getReports() async {
    return await api.getReports();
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