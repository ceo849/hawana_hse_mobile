import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/action_plans_api.dart';
import '../config/api_config.dart';
import '../models/action_plan.dart';
import '../services/action_plans_service.dart';

class ActionPlansScreen extends StatefulWidget {
  const ActionPlansScreen({super.key});

  @override
  State<ActionPlansScreen> createState() => _ActionPlansScreenState();
}

class _ActionPlansScreenState extends State<ActionPlansScreen> {
  late final ActionPlansService _service;

  @override
  void initState() {
    super.initState();

    final client = ApiClient(
      baseUrl: ApiConfig.baseUrl,
    );

    final api = ActionPlansApi(client);

    _service = ActionPlansService(api);
  }

  Future<List<ActionPlan>> _loadPlans() {
    return _service.getActionPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Action Plans'),
      ),
      body: FutureBuilder<List<ActionPlan>>(
        future: _loadPlans(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final plans = snapshot.data ?? [];

          if (plans.isEmpty) {
            return const Center(
              child: Text('No action plans found'),
            );
          }

          return ListView.builder(
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final plan = plans[index];

              return ListTile(
                leading: const Icon(Icons.assignment),
                title: Text(plan.description),
                subtitle: Text('Status: ${plan.status}'),
              );
            },
          );
        },
      ),
    );
  }
}