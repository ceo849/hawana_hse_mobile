import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/action_plans/action_plans_screen.dart';
import '../features/safety_reports/safety_reports_provider.dart';
import '../features/safety_reports/safety_reports_screen.dart';
import 'create_safety_report_screen.dart';

class DashboardScreen extends ConsumerWidget {
  final VoidCallback onLogout;

  const DashboardScreen({
    super.key,
    required this.onLogout,
  });

  Future<void> _openCreateSafetyReport(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateSafetyReportScreen(),
      ),
    );

    if (created == true) {
      ref.invalidate(safetyReportsProvider);
      ref.invalidate(safetyReportsCurrentPageProvider);
      ref.invalidate(safetyReportsTotalPagesProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hawana HSE Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onLogout,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Field Operations',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Quick access to mobile operational modules.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 24),
          _DashboardModuleCard(
            icon: Icons.add_box_outlined,
            title: 'Create Safety Report',
            subtitle: 'Create a new field safety report from mobile.',
            onTap: () {
              _openCreateSafetyReport(context, ref);
            },
          ),
          const SizedBox(height: 16),
          _DashboardModuleCard(
            icon: Icons.warning_amber_rounded,
            title: 'Safety Reports',
            subtitle: 'View field safety reports and their current status.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SafetyReportsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _DashboardModuleCard(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Action Plans',
            subtitle: 'Track corrective actions and follow-up items.',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ActionPlansScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DashboardModuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardModuleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 30,
                color: Colors.blueGrey,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.black45,
              ),
            ],
          ),
        ),
      ),
    );
  }
}