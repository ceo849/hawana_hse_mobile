import 'package:flutter/material.dart';

import '../models/action_plan.dart';
import '../screens/action_plan_details_screen.dart';

class ActionPlanItem extends StatelessWidget {
  final ActionPlan plan;

  const ActionPlanItem({
    super.key,
    required this.plan,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'verified':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: ListTile(
        leading: Icon(
          Icons.assignment,
          color: _statusColor(plan.status),
        ),
        title: Text(plan.title), // ✔ بدل description
        subtitle: Text('Status: ${plan.status}'),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ActionPlanDetailsScreen(
                actionPlanId: plan.id, // ✅ مهم جدًا
                title: plan.title,
                status: plan.status,
              ),
            ),
          );
        },
      ),
    );
  }
}