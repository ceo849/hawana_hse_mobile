import '../api/action_plans_api.dart';
import '../models/action_plan.dart';

class ActionPlansService {
  final ActionPlansApi api;

  const ActionPlansService(this.api);

  Future<List<ActionPlan>> getActionPlans() async {
    final plans = await api.getActionPlans();

    plans.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return plans;
  }
}