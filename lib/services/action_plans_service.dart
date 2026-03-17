import '../api/action_plans_api.dart';
import '../models/action_plan.dart';

class ActionPlansService {
  final ActionPlansApi api;

  const ActionPlansService(this.api);

  Future<List<ActionPlan>> getActionPlans() async {
    return await api.getActionPlans();
  }

  Future<List<ActionPlan>> getByReportId(String safetyReportId) async {
    final plans = await api.getActionPlans();

    return plans
        .where((plan) => plan.safetyReportId == safetyReportId)
        .toList();
  }

  Future<void> createActionPlan({
    required String safetyReportId,
    required String title,
    required String description,
    required String dueDate,
  }) async {
    await api.createActionPlan(
      safetyReportId: safetyReportId,
      title: title,
      description: description,
      dueDate: dueDate,
    );
  }

  // ✅ NEW — Update Status
  Future<void> updateStatus({
    required String actionPlanId,
    required String status,
  }) async {
    await api.updateStatus(
      actionPlanId: actionPlanId,
      status: status,
    );
  }
}