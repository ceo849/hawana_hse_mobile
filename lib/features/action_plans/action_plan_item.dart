import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../config/api_config.dart';
import '../safety_reports/safety_reports_provider.dart';
import 'action_plan.dart';
import 'action_plan_details_screen.dart';
import 'action_plans_api.dart';
import 'action_plans_provider.dart';
import 'action_plans_service.dart';

class ActionPlanItem extends ConsumerWidget {
  final ActionPlan plan;

  const ActionPlanItem({
    super.key,
    required this.plan,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'OPEN':
        return Colors.red;
      case 'IN_PROGRESS':
        return Colors.orange;
      case 'COMPLETED':
        return Colors.blue;
      case 'VERIFIED':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  List<String> _allowedNextStatuses(String currentStatus) {
    switch (currentStatus) {
      case 'OPEN':
        return ['OPEN', 'IN_PROGRESS'];
      case 'IN_PROGRESS':
        return ['IN_PROGRESS', 'COMPLETED'];
      case 'COMPLETED':
        return ['COMPLETED', 'VERIFIED'];
      case 'VERIFIED':
        return ['VERIFIED'];
      default:
        return [currentStatus];
    }
  }

  String _formatDate(DateTime? value) {
    if (value == null) return 'N/A';
    return DateFormat('yyyy-MM-dd HH:mm').format(value.toLocal());
  }

  Future<void> _updateStatus(
    WidgetRef ref,
    BuildContext context,
    String newStatus,
  ) async {
    if (newStatus == plan.status) return;

    try {
      final client = ApiClient(baseUrl: ApiConfig.baseUrl);
      final api = ActionPlansApi(client);
      final service = ActionPlansService(api);

      await service.updateActionPlanStatus(
        actionPlanId: plan.id,
        status: newStatus,
      );

      ref.invalidate(actionPlansProvider);
      ref.invalidate(safetyReportsProvider);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusColor = _statusColor(plan.status);
    final allowedStatuses = _allowedNextStatuses(plan.status);
    final isLocked = plan.status == 'VERIFIED';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ActionPlanDetailsScreen(plan: plan),
            ),
          );

          ref.invalidate(actionPlansProvider);
          ref.invalidate(safetyReportsProvider);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      plan.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      plan.status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                plan.description.isNotEmpty ? plan.description : 'No description',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 10),
              Text(
                'ID: ${plan.id}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Created: ${_formatDate(plan.createdAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Updated: ${_formatDate(plan.updatedAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              if (plan.dueDate != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Due: ${_formatDate(plan.dueDate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              if (!isLocked)
                DropdownButton<String>(
                  value: plan.status,
                  isExpanded: true,
                  items: allowedStatuses.map((status) {
                    final isCurrent = status == plan.status;

                    return DropdownMenuItem<String>(
                      value: status,
                      child: Text(
                        isCurrent ? status : 'Change to $status',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null || value == plan.status) return;
                    _updateStatus(ref, context, value);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}