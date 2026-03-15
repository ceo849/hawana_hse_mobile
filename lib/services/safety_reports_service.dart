import '../api/safety_reports_api.dart';
import '../models/safety_report.dart';

class SafetyReportsService {
  final SafetyReportsApi api;

  const SafetyReportsService(this.api);

  Future<List<SafetyReport>> getReports() async {
    final reports = await api.fetchReports();

    reports.sort((a, b) => b.id.compareTo(a.id));

    return reports;
  }
}