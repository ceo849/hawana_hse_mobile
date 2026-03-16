import 'package:flutter/material.dart';

import 'safety_reports_screen.dart';

class DashboardScreen extends StatelessWidget {
  final String accessToken;
  final VoidCallback onLogout;

  const DashboardScreen({
    super.key,
    required this.accessToken,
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
            onPressed: onLogout,
          ),
        ],
      ),
      body: Center(
        child: ElevatedButton(
          child: const Text("Safety Reports"),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SafetyReportsScreen(
                  accessToken: accessToken,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}