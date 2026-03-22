import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/status_badge.dart';
import '../action_plans/action_plan.dart';
import '../action_plans/action_plan_card.dart';
import '../action_plans/action_plans_provider.dart';
import '../action_plans/create_action_plan_screen.dart';
import 'safety_report.dart';
import 'safety_reports_provider.dart';

class SafetyReportDetailsScreen extends ConsumerStatefulWidget {
  final SafetyReport report;

  const SafetyReportDetailsScreen({
    super.key,
    required this.report,
  });

  @override
  ConsumerState<SafetyReportDetailsScreen> createState() =>
      _SafetyReportDetailsScreenState();
}

class _SafetyReportDetailsScreenState
    extends ConsumerState<SafetyReportDetailsScreen> {
  late String _currentStatus;
  String? _error;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.report.status;
  }

  Future<void> _refreshRelatedData() async {
    ref.invalidate(actionPlansProvider);
    ref.invalidate(actionPlansByReportProvider(widget.report.id));
    ref.invalidate(safetyReportsProvider);

    try {
      final plans =
          await ref.read(actionPlansByReportProvider(widget.report.id).future);

      if (!mounted) return;

      setState(() {
        _currentStatus = _deriveSafetyReportStatus(plans);
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Refresh failed: $e';
      });
    }
  }

  bool get _isLocked =>
      _currentStatus == 'CLOSED' || _currentStatus == 'VERIFIED';

  Future<void> _openCreateActionPlan() async {
    if (_isLocked) return;

    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateActionPlanScreen(
          safetyReportId: widget.report.id,
        ),
      ),
    );

    if (!mounted) return;

    if (created == true) {
      await _refreshRelatedData();
    }
  }

  String _deriveSafetyReportStatus(List<ActionPlan> plans) {
    if (plans.isEmpty) return 'OPEN';

    final allVerified = plans.every((plan) => plan.status == 'VERIFIED');
    if (allVerified) return 'CLOSED';

    final hasStarted = plans.any(
      (plan) =>
          plan.status == 'IN_PROGRESS' ||
          plan.status == 'COMPLETED' ||
          plan.status == 'VERIFIED',
    );

    if (hasStarted) return 'IN_PROGRESS';

    return 'OPEN';
  }

  Widget _buildStatusSection(String status) {
    return Row(
      children: [
        const Text(
          'Status: ',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        StatusBadge(status: status),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final actionPlansAsync =
        ref.watch(actionPlansByReportProvider(widget.report.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Report Details'),
      ),
      floatingActionButton: _isLocked
          ? null
          : FloatingActionButton(
              onPressed: _openCreateActionPlan,
              child: const Icon(Icons.add),
            ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              widget.report.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.report.description.isNotEmpty
                  ? widget.report.description
                  : 'No description',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            actionPlansAsync.when(
              loading: () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusSection(_currentStatus),
                  const SizedBox(height: 12),
                  const Text(
                    'Safety report status is managed automatically from action plan workflow.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 28),
                  const Text(
                    'Related Action Plans',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ],
              ),
              error: (err, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusSection(_currentStatus),
                  const SizedBox(height: 12),
                  const Text(
                    'Safety report status is managed automatically from action plan workflow.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 28),
                  const Text(
                    'Related Action Plans',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Error: $err'),
                ],
              ),
              data: (plans) {
                final derivedStatus = _deriveSafetyReportStatus(plans);

                if (_currentStatus != derivedStatus) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    setState(() {
                      _currentStatus = derivedStatus;
                    });
                  });
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusSection(derivedStatus),
                    const SizedBox(height: 12),
                    const Text(
                      'Safety report status is managed automatically from action plan workflow.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 28),
                    const Text(
                      'Related Action Plans',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (plans.isEmpty)
                      const Text('No related action plans found')
                    else
                      Column(
                        children: plans.map((ActionPlan plan) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ActionPlanCard(
                              plan: plan,
                              onUpdated: () async {
                                await _refreshRelatedData();
                              },
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}