import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/widgets/status_badge.dart';
import 'safety_report.dart';
import 'safety_report_details_screen.dart';

class SafetyReportItem extends StatelessWidget {
  final SafetyReport report;

  const SafetyReportItem({
    super.key,
    required this.report,
  });

  String _formatDate(DateTime? value) {
    if (value == null) return 'N/A';
    return DateFormat('yyyy-MM-dd HH:mm').format(value.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SafetyReportDetailsScreen(report: report),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      report.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusBadge(status: report.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                report.description.isNotEmpty
                    ? report.description
                    : 'No description',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 10),
              Text(
                'ID: ${report.id}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Created: ${_formatDate(report.createdAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Updated: ${_formatDate(report.updatedAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}