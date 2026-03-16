import '../models/action_plan.dart';
import 'api_client.dart';

class ActionPlansApi {
  final ApiClient client;

  ActionPlansApi(this.client);

  Future<List<ActionPlan>> getActionPlans() async {
    final data = await client.get('/v1/action-plans');

    final List list = data is List ? data : data['data'];

    return list.map((e) => ActionPlan.fromJson(e)).toList();
  }
}