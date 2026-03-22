import 'package:flutter/foundation.dart';

import '../../api/api_client.dart';
import 'action_plan.dart';
import 'action_plans_service.dart';

class ActionPlansApi {
  final ApiClient client;

  const ActionPlansApi(this.client);

  Future<List<ActionPlan>> getActionPlans() async {
    final response = await client.get('/action-plans');
    final data = response['data'];

    final List list = data is List ? data : [];

    return list.map((e) => ActionPlan.fromJson(e)).toList();
  }

  Future<PaginatedActionPlansResult> getActionPlansPaginated({
    int page = 1,
    int limit = 20,
    String? safetyReportId,
    String? status,
  }) async {
    var path = '/action-plans/paginated?page=$page&limit=$limit';

    if (safetyReportId != null && safetyReportId.isNotEmpty) {
      path += '&safetyReportId=$safetyReportId';
    }

    if (status != null && status.isNotEmpty) {
      path += '&status=$status';
    }

    debugPrint('ACTION PLANS PATH: $path');

    final response = await client.get(path);

    final data = response['data'];
    final meta = response['meta'] ?? {};

    final List list = data is List ? data : [];
    final plans = list.map((e) => ActionPlan.fromJson(e)).toList();

    return PaginatedActionPlansResult(
      plans: plans,
      page: meta['page'] ?? page,
      limit: meta['limit'] ?? limit,
      total: meta['total'] ?? plans.length,
      totalPages: meta['totalPages'] ?? 1,
    );
  }

  Future<List<ActionPlan>> getActionPlansByReport(String safetyReportId) async {
    final result = await getActionPlansPaginated(
      page: 1,
      limit: 100,
      safetyReportId: safetyReportId,
    );

    return result.plans;
  }

  Future<void> createActionPlan({
    required String title,
    required String description,
    required String safetyReportId,
    String? dueDate,
  }) async {
    await client.post(
      '/action-plans',
      {
        'title': title,
        'description': description,
        'safetyReportId': safetyReportId,
        if (dueDate != null && dueDate.isNotEmpty) 'dueDate': dueDate,
      },
    );
  }

  Future<void> updateActionPlanStatus({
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