import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../api/safety_reports_api.dart';
import '../config/api_config.dart';
import '../models/safety_report.dart';
import '../services/safety_reports_service.dart';

class SafetyReportsScreen extends StatefulWidget {
  final String accessToken;

  const SafetyReportsScreen({
    super.key,
    required this.accessToken,
  });

  @override
  State<SafetyReportsScreen> createState() => _SafetyReportsScreenState();
}

class _SafetyReportsScreenState extends State<SafetyReportsScreen> {
  late final SafetyReportsService service;

  @override
  void initState() {
    super.initState();

    final client = ApiClient(
      baseUrl: ApiConfig.baseUrl,
      accessToken: widget.accessToken,
    );

    final api = SafetyReportsApi(client);

    service = SafetyReportsService(api);
  }

  Future<List<SafetyReport>> _loadReports() {
    return service.getReports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Reports'),
      ),
      body: FutureBuilder<List<SafetyReport>>(
        future: _loadReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final reports = snapshot.data ?? [];

          if (reports.isEmpty) {
            return const Center(
              child: Text('No safety reports found'),
            );
          }

          return ListView.builder(
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];

              return ListTile(
                leading: const Icon(Icons.warning),
                title: Text(report.description),
                subtitle: Text('Status: ${report.status}'),
              );
            },
          );
        },
      ),
    );
  }
}