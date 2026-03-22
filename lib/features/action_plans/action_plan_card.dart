import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/widgets/status_badge.dart';
import 'action_plan.dart';
import 'action_plan_details_screen.dart';

class ActionPlanCard extends StatelessWidget {
  final ActionPlan plan;
  final VoidCallback? onUpdated;

  const ActionPlanCard({
    super.key,
    required this.plan,
    this.onUpdated,
  });

  String _formatDate(DateTime? value) {
    if (value == null) return 'N/A';
    return DateFormat('yyyy-MM-dd').format(value.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(plan.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plan.description.isNotEmpty
                  ? plan.description
                  : 'No description',
            ),
            if (plan.dueDate != null) ...[
              const SizedBox(height: 4),
              Text(
                'Due: ${_formatDate(plan.dueDate)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ],
        ),
        trailing: StatusBadge(status: plan.status),
        onTap: () async {
          final updated = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => ActionPlanDetailsScreen(plan: plan),
            ),
          );

          if (updated == true && onUpdated != null) {
            onUpdated!();
          }
        },
      ),
    );
  }
}