import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/api_client.dart';
import '../../config/api_config.dart';
import 'action_plan.dart';
import 'action_plans_api.dart';
import 'action_plans_service.dart';

final actionPlansServiceProvider = Provider<ActionPlansService>((ref) {
  final client = ApiClient(baseUrl: ApiConfig.baseUrl);
  final api = ActionPlansApi(client);
  return ActionPlansService(api);
});

final actionPlansCurrentPageProvider = StateProvider<int>((ref) => 1);
final actionPlansTotalPagesProvider = StateProvider<int>((ref) => 1);

final actionPlansStatusFilterProvider = StateProvider<String?>((ref) => null);

final actionPlansProvider = FutureProvider<List<ActionPlan>>((ref) async {
  final service = ref.watch(actionPlansServiceProvider);
  final currentPage = ref.watch(actionPlansCurrentPageProvider);
  final status = ref.watch(actionPlansStatusFilterProvider);

  final result = await service.getActionPlansPaginated(
    page: currentPage,
    limit: 20,
    status: status,
  );

  ref.read(actionPlansTotalPagesProvider.notifier).state = result.totalPages;

  return result.plans;
});

final actionPlansByReportProvider =
    FutureProvider.family<List<ActionPlan>, String>((ref, reportId) async {
  final service = ref.watch(actionPlansServiceProvider);

  final result = await service.getActionPlansPaginated(
    page: 1,
    limit: 100,
    safetyReportId: reportId,
  );

  return result.plans;
});