import 'package:flutter/material.dart';

import '../api/action_plans_api.dart';
import '../api/api_client.dart';
import '../config/api_config.dart';
import '../models/action_plan.dart';
import '../services/action_plans_service.dart';
import 'create_action_plan_screen.dart';

class SafetyReportDetailsScreen extends StatefulWidget {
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

  @override
  State<SafetyReportDetailsScreen> createState() =>
      _SafetyReportDetailsScreenState();
}

class _SafetyReportDetailsScreenState extends State<SafetyReportDetailsScreen> {
  late Future<List<ActionPlan>> _actionPlansFuture;

  @override
  void initState() {
    super.initState();
    _loadActionPlans();
  }

  void _loadActionPlans() {
    final client = ApiClient(baseUrl: ApiConfig.baseUrl);
    final api = ActionPlansApi(client);
    final service = ActionPlansService(api);

    _actionPlansFuture = service.getByReportId(widget.reportId);
  }

  Future<void> _openCreateActionPlan(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateActionPlanScreen(
          reportId: widget.reportId,
          reportTitle: widget.title,
        ),
      ),
    );

    if (context.mounted && result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Action Plan created successfully'),
        ),
      );

      setState(() {
        _loadActionPlans();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    Text(widget.title),
                    const SizedBox(height: 20),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(widget.description),
                    const SizedBox(height: 20),
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Chip(label: Text(widget.status)),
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
            FutureBuilder<List<ActionPlan>>(
              future: _actionPlansFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return const Text('Error loading action plans');
                }

                final plans = snapshot.data ?? [];

                if (plans.isEmpty) {
                  return const Text('No action plans yet');
                }

                return Column(
                  children: plans.map((plan) {
                    return Card(
                      child: ListTile(
                        title: Text(plan.title),
                        subtitle: Text(plan.description),
                        trailing: Chip(
                          label: Text(plan.status),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _openCreateActionPlan(context),
              icon: const Icon(Icons.add_task),
              label: const Text('Create Action Plan'),
            ),
          ],
        ),
      ),
    );
  }
}