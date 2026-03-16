import 'package:flutter/material.dart';

import 'safety_reports_screen.dart';
import 'action_plans_screen.dart';
import '../auth/token_store.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onLogout;

  const DashboardScreen({
    super.key,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hawana HSE Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              TokenStore.clear();
              onLogout();
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              child: const Text('Safety Reports'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SafetyReportsScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              child: const Text('Action Plans'),
              onPressed: () {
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
      ),
    );
  }
}