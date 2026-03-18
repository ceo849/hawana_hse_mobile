import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/action_plan.dart';
import '../providers/action_plans_provider.dart';
import '../widgets/action_plan_item.dart';

class ActionPlansScreen extends ConsumerWidget {
  const ActionPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(actionPlansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Action Plans'),
      ),
      body: plansAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (err, _) => Center(
          child: Text('Error: $err'),
        ),
        data: (plans) {
          if (plans.isEmpty) {
            return const Center(
              child: Text('No action plans found'),
            );
          }

          return ListView.builder(
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final ActionPlan plan = plans[index];

              return ActionPlanItem(
                plan: plan,
              );
            },
          );
        },
      ),
    );
  }
}