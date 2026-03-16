import 'package:flutter/material.dart';

import '../models/safety_report.dart';
import '../screens/safety_report_details_screen.dart';

class SafetyReportItem extends StatelessWidget {
  final SafetyReport report;

  const SafetyReportItem({
    super.key,
    required this.report,
  });

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      case 'verified':
        return Colors.purple;
      default:
        return Colors.black54;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: ListTile(
        leading: Icon(
          Icons.warning,
          color: _statusColor(report.status),
        ),
        title: Text(report.description),
        subtitle: Text('Status: ${report.status}'),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SafetyReportDetailsScreen(
                title: report.description,
                status: report.status,
              ),
            ),
          );
        },
      ),
    );
  }
}