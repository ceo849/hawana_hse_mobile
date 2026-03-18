import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/action_plans_api.dart';
import '../config/api_config.dart';
import '../models/action_plan.dart';
import '../services/action_plans_service.dart';

final actionPlansServiceProvider = Provider<ActionPlansService>((ref) {
  final client = ApiClient(baseUrl: ApiConfig.baseUrl);
  final api = ActionPlansApi(client);
  return ActionPlansService(api);
});

final actionPlansProvider =
    FutureProvider<List<ActionPlan>>((ref) async {
  final service = ref.read(actionPlansServiceProvider);
  return service.getActionPlans();
});

final actionPlansByReportProvider =
    FutureProvider.family<List<ActionPlan>, String>((ref, reportId) async {
  final service = ref.read(actionPlansServiceProvider);
  final plans = await service.getActionPlans();

  return plans
      .where((plan) => plan.safetyReportId == reportId)
      .toList();
});