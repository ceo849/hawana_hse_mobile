import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../config/api_config.dart';
import 'action_plan.dart';
import 'action_plans_api.dart';
import 'action_plans_service.dart';

class ActionPlanDetailsScreen extends StatefulWidget {
  final ActionPlan plan;

  const ActionPlanDetailsScreen({
    super.key,
    required this.plan,
  });

  @override
  State<ActionPlanDetailsScreen> createState() =>
      _ActionPlanDetailsScreenState();
}

class _ActionPlanDetailsScreenState extends State<ActionPlanDetailsScreen> {
  late String _currentStatus;
  bool _loading = false;
  bool _hasChanges = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.plan.status;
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

  Future<void> _updateStatus(String newStatus) async {
    if (newStatus == _currentStatus) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final client = ApiClient(baseUrl: ApiConfig.baseUrl);
      final api = ActionPlansApi(client);
      final service = ActionPlansService(api);

      await service.updateActionPlanStatus(
        actionPlanId: widget.plan.id,
        status: newStatus,
      );

      if (!mounted) return;

      setState(() {
        _currentStatus = newStatus;
        _hasChanges = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    }
  }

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

  String _formatDueDate(DateTime? dueDate) {
    if (dueDate == null) {
      return 'No due date';
    }

    return DateFormat('yyyy-MM-dd').format(dueDate.toLocal());
  }

  Future<bool> _handleBack() async {
    Navigator.pop(context, _hasChanges);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(_currentStatus);
    final isLocked = _currentStatus == 'VERIFIED';
    final allowedStatuses = _allowedNextStatuses(_currentStatus);

    final dropdownValue = allowedStatuses.contains(_currentStatus)
        ? _currentStatus
        : allowedStatuses.first;

    return WillPopScope(
      onWillPop: _handleBack,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context, _hasChanges);
            },
          ),
          title: const Text('Action Plan Details'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Text(
                widget.plan.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.plan.description.isNotEmpty
                    ? widget.plan.description
                    : 'No description',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text(
                    'Status: ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _currentStatus,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Due Date: ${_formatDueDate(widget.plan.dueDate)}',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: dropdownValue,
                decoration: const InputDecoration(
                  labelText: 'Update Status',
                  border: OutlineInputBorder(),
                ),
                items: allowedStatuses.map((status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (_loading || isLocked)
                    ? null
                    : (value) {
                        if (value == null || value == _currentStatus) return;
                        _updateStatus(value);
                      },
              ),
              const SizedBox(height: 16),
              if (isLocked)
                const Text(
                  'Verified action plans are locked and cannot be modified.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}