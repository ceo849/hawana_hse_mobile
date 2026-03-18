import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api_client.dart';
import '../../config/api_config.dart';
import 'safety_report.dart';
import 'safety_reports_api.dart';
import 'safety_reports_service.dart';

final safetyReportsServiceProvider = Provider<SafetyReportsService>((ref) {
  final client = ApiClient(baseUrl: ApiConfig.baseUrl);
  final api = SafetyReportsApi(client);
  return SafetyReportsService(api);
});

final safetyReportsCurrentPageProvider = StateProvider<int>((ref) => 1);
final safetyReportsTotalPagesProvider = StateProvider<int>((ref) => 1);

// ✅ ده الجديد
final safetyReportsStatusFilterProvider = StateProvider<String?>((ref) => null);

final safetyReportsProvider = FutureProvider<List<SafetyReport>>((ref) async {
  final service = ref.read(safetyReportsServiceProvider);

  final currentPage = ref.watch(safetyReportsCurrentPageProvider);
  final status = ref.watch(safetyReportsStatusFilterProvider);

  final result = await service.getReports(
    page: currentPage,
    limit: 10,
    status: status, // 🔥 دي كانت ناقصة
  );

  ref.read(safetyReportsTotalPagesProvider.notifier).state =
      result.totalPages;

  return result.reports;
});