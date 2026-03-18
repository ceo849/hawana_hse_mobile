import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/action_plan.dart';
import '../../providers/action_plans_provider.dart';
import '../../widgets/action_plan_card.dart';
import '../../screens/create_action_plan_screen.dart';

class SafetyReportDetailsScreen extends ConsumerWidget {
  final String reportId;
  final String title;
  final String description;
  final String status;

  const SafetyReportDetailsScreen({
    super.key,
    required this.reportId,
    required this.title,
    required this.description,
    required this.status,
  });

  Future<void> _openCreateActionPlan(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateActionPlanScreen(
          reportId: reportId,
          reportTitle: title,
        ),
      ),
    );

    if (context.mounted && result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Action Plan created successfully'),
        ),
      );

      ref.invalidate(actionPlansByReportProvider(reportId));
      ref.invalidate(actionPlansProvider);
    }
  }

  Future<void> _updateStatus(
    BuildContext context,
    WidgetRef ref,
    ActionPlan plan,
    String newStatus,
  ) async {
    try {
      final service = ref.read(actionPlansServiceProvider);

      await service.updateStatus(
        actionPlanId: plan.id,
        status: newStatus,
      );

      ref.invalidate(actionPlansByReportProvider(reportId));
      ref.invalidate(actionPlansProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to $newStatus'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update status'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actionPlansAsync = ref.watch(actionPlansByReportProvider(reportId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Report Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Title',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(title),
                    const SizedBox(height: 20),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(description),
                    const SizedBox(height: 20),
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Chip(label: Text(status)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Action Plans',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            actionPlansAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (err, _) => const Text('Error loading action plans'),
              data: (plans) {
                if (plans.isEmpty) {
                  return const Text('No action plans yet');
                }

                return Column(
                  children: plans.map((ActionPlan plan) {
                    return ActionPlanCard(
                      plan: plan,
                      onStart: plan.status == 'OPEN'
                          ? () => _updateStatus(
                                context,
                                ref,
                                plan,
                                'IN_PROGRESS',
                              )
                          : null,
                      onComplete: plan.status == 'IN_PROGRESS'
                          ? () => _updateStatus(
                                context,
                                ref,
                                plan,
                                'COMPLETED',
                              )
                          : null,
                      onVerify: plan.status == 'COMPLETED'
                          ? () => _updateStatus(
                                context,
                                ref,
                                plan,
                                'VERIFIED',
                              )
                          : null,
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _openCreateActionPlan(context, ref),
              icon: const Icon(Icons.add_task),
              label: const Text('Create Action Plan'),
            ),
          ],
        ),
      ),
    );
  }
}