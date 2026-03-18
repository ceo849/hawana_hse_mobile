import 'package:flutter/material.dart';

import '../api/action_plans_api.dart';
import '../api/api_client.dart';
import '../config/api_config.dart';
import '../services/action_plans_service.dart';

class ActionPlanDetailsScreen extends StatefulWidget {
  final String actionPlanId;
  final String title;
  final String status;

  const ActionPlanDetailsScreen({
    super.key,
    required this.actionPlanId,
    required this.title,
    required this.status,
  });

  @override
  State<ActionPlanDetailsScreen> createState() =>
      _ActionPlanDetailsScreenState();
}

class _ActionPlanDetailsScreenState extends State<ActionPlanDetailsScreen> {
  late String currentStatus;
  bool isUpdating = false;

  static const Map<String, String> _allowedTransitions = {
    'OPEN': 'IN_PROGRESS',
    'IN_PROGRESS': 'COMPLETED',
    'COMPLETED': 'VERIFIED',
  };

  static const Map<String, String> _actionLabels = {
    'OPEN': 'Start Work',
    'IN_PROGRESS': 'Mark Completed',
    'COMPLETED': 'Verify',
  };

  @override
  void initState() {
    super.initState();
    currentStatus = widget.status.trim().toUpperCase();
  }

  String? _getNextStatus() {
    return _allowedTransitions[currentStatus];
  }

  String? _getNextLabel() {
    return _actionLabels[currentStatus];
  }

  bool _canMove() {
    final nextStatus = _getNextStatus();
    final nextLabel = _getNextLabel();

    return !isUpdating && nextStatus != null && nextLabel != null;
  }

  Future<void> _moveToNextStatus() async {
    final nextStatus = _getNextStatus();

    if (nextStatus == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid workflow transition'),
        ),
      );
      return;
    }

    setState(() {
      isUpdating = true;
    });

    try {
      final client = ApiClient(baseUrl: ApiConfig.baseUrl);
      final api = ActionPlansApi(client);
      final service = ActionPlansService(api);

      await service.updateStatus(
        actionPlanId: widget.actionPlanId,
        status: nextStatus,
      );

      setState(() {
        currentStatus = nextStatus;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status updated successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nextLabel = _getNextLabel();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Action Plan Details'),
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
                      'Action Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.title,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Chip(
                      label: Text(currentStatus),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_canMove())
              ElevatedButton(
                onPressed: _moveToNextStatus,
                child: isUpdating
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(nextLabel!),
              ),
          ],
        ),
      ),
    );
  }
}