import 'package:flutter/material.dart';

import '../models/action_plan.dart';

class ActionPlanCard extends StatelessWidget {
  final ActionPlan plan;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;
  final VoidCallback? onVerify;

  const ActionPlanCard({
    super.key,
    required this.plan,
    this.onStart,
    this.onComplete,
    this.onVerify,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'OPEN':
        return Colors.orange;
      case 'IN_PROGRESS':
        return Colors.blue;
      case 'COMPLETED':
        return Colors.green;
      case 'VERIFIED':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Widget? _buildActionButton() {
    switch (plan.status) {
      case 'OPEN':
        return ElevatedButton(
          onPressed: onStart,
          child: const Text('Start'),
        );
      case 'IN_PROGRESS':
        return ElevatedButton(
          onPressed: onComplete,
          child: const Text('Complete'),
        );
      case 'COMPLETED':
        return ElevatedButton(
          onPressed: onVerify,
          child: const Text('Verify'),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionButton = _buildActionButton();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              plan.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(plan.description),
            const SizedBox(height: 10),
            Row(
              children: [
                Chip(
                  label: Text(plan.status),
                  backgroundColor: _statusColor(plan.status).withOpacity(0.15),
                ),
                const Spacer(),
                if (actionButton != null) actionButton,
              ],
            ),
          ],
        ),
      ),
    );
  }
}