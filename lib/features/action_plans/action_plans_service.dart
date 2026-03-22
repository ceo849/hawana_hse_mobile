import 'action_plan.dart';
import 'action_plans_api.dart';

class PaginatedActionPlansResult {
  final List<ActionPlan> plans;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const PaginatedActionPlansResult({
    required this.plans,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });
}

class ActionPlansService {
  final ActionPlansApi api;

  const ActionPlansService(this.api);

  Future<List<ActionPlan>> getActionPlans() {
    return api.getActionPlans();
  }

  Future<PaginatedActionPlansResult> getActionPlansPaginated({
    int page = 1,
    int limit = 20,
    String? safetyReportId,
    String? status,
  }) {
    return api.getActionPlansPaginated(
      page: page,
      limit: limit,
      safetyReportId: safetyReportId,
      status: status,
    );
  }

  Future<List<ActionPlan>> getActionPlansByReport(String safetyReportId) {
    return api.getActionPlansByReport(safetyReportId);
  }

  Future<void> createActionPlan({
    required String title,
    required String description,
    required String safetyReportId,
    String? dueDate,
  }) {
    return api.createActionPlan(
      title: title,
      description: description,
      safetyReportId: safetyReportId,
      dueDate: dueDate,
    );
  }

  Future<void> updateActionPlanStatus({
    required String actionPlanId,
    required String status,
  }) {
    return api.updateActionPlanStatus(
      actionPlanId: actionPlanId,
      status: status,
    );
  }
}