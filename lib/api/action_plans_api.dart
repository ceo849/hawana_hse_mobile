import '../models/action_plan.dart';
import 'api_client.dart';

class ActionPlansApi {
  final ApiClient client;

  const ActionPlansApi(this.client);

  Future<List<ActionPlan>> getActionPlans() async {
    final response = await client.get('/action-plans');
    final data = response['data'];

    final List list = data is List ? data : (data?['data'] ?? []);

    return list.map((e) => ActionPlan.fromJson(e)).toList();
  }

  Future<void> createActionPlan({
    required String safetyReportId,
    required String title,
    required String description,
    required String dueDate,
  }) async {
    await client.post(
      '/action-plans',
      {
        'safetyReportId': safetyReportId,
        'title': title,
        'description': description,
        'dueDate': dueDate,
      },
    );
  }

  Future<void> updateStatus({
    required String actionPlanId,
    required String status,
  }) async {
    await client.patch(
      '/action-plans/$actionPlanId/status',
      {
        'status': status,
      },
    );
  }
}