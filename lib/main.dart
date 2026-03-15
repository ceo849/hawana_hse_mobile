import 'package:flutter/material.dart';

import 'api/safety_reports_api.dart';
import 'models/safety_report.dart';
import 'services/safety_reports_service.dart';

const String apiBase = 'http://localhost:3001';
const String accessToken =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIzMTRhNmRlNC1lYmUxLTRiYmEtODc5YS0zY2RlOTgwNDFkYzYiLCJlbWFpbCI6InZpZXdlckBoYXdhbmEuY29tIiwicm9sZSI6IlZJRVdFUiIsImNvbXBhbnlJZCI6ImZjYjMwN2JjLWVhNmEtNGE3Ni05NmIxLThlNWUwZGY5MTFlOCIsImlhdCI6MTc3MzYxNjU3NywiZXhwIjoxNzczNjE3NDc3fQ.lRCcqCcECrw_GypuE5_dwunl9qw8sztr-bIuidTCGkI';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hawana HSE',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hawana HSE Dashboard'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SafetyReportsPage(),
              ),
            );
          },
          child: const Text('Safety Reports'),
        ),
      ),
    );
  }
}

class SafetyReportsPage extends StatefulWidget {
  const SafetyReportsPage({super.key});

  @override
  State<SafetyReportsPage> createState() => _SafetyReportsPageState();
}

class _SafetyReportsPageState extends State<SafetyReportsPage> {
  late final SafetyReportsService _service;

  bool loading = true;
  String? error;
  List<SafetyReport> reports = [];

  @override
  void initState() {
    super.initState();

    final api = SafetyReportsApi(
      baseUrl: apiBase,
      accessToken: accessToken,
    );

    _service = SafetyReportsService(api);
    loadReports();
  }

  Future<void> loadReports() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final loadedReports = await _service.getReports();

      setState(() {
        reports = loadedReports;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Safety Reports'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Safety Reports'),
        ),
        body: Center(
          child: Text(
            error!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Reports'),
      ),
      body: ListView.builder(
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];

          return ListTile(
            leading: const Icon(Icons.warning),
            title: Text(report.description),
            subtitle: Text('Status: ${report.status}'),
          );
        },
      ),
    );
  }
}