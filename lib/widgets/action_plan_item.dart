import 'package:flutter/material.dart';
import '../models/action_plan.dart';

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
        title: Text(plan.description),
        subtitle: Text('Status: ${plan.status}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}