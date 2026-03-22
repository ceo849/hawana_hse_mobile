import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connectivity_provider.dart';
import 'safety_report.dart';
import 'safety_report_item.dart';
import 'safety_reports_provider.dart';

class SafetyReportsScreen extends ConsumerWidget {
  const SafetyReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(safetyReportsProvider);
    final currentPage = ref.watch(safetyReportsCurrentPageProvider);
    final totalPages = ref.watch(safetyReportsTotalPagesProvider);
    final selectedStatus = ref.watch(safetyReportsStatusFilterProvider);
    final isOfflineAsync = ref.watch(isOfflineProvider);

    final isOffline = isOfflineAsync.maybeWhen(
      data: (value) => value,
      orElse: () => false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Reports'),
        actions: [
          isOffline
              ? const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.wifi_off,
                    color: Colors.red,
                  ),
                )
              : const SizedBox(),
        ],
      ),
      body: reportsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 10),
              const Text(
                'Something went wrong',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: isOffline
                    ? null
                    : () {
                        ref.invalidate(safetyReportsProvider);
                      },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (reports) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: DropdownButton<String?>(
                  value: selectedStatus,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text('ALL'),
                    ),
                    DropdownMenuItem<String?>(
                      value: 'OPEN',
                      child: Text('OPEN'),
                    ),
                    DropdownMenuItem<String?>(
                      value: 'CLOSED',
                      child: Text('CLOSED'),
                    ),
                  ],
                  onChanged: (value) {
                    ref.read(safetyReportsCurrentPageProvider.notifier).state = 1;
                    ref.read(safetyReportsStatusFilterProvider.notifier).state =
                        value;
                  },
                ),
              ),
              Expanded(
                child: reports.isEmpty
                    ? const Center(
                        child: Text('No safety reports found'),
                      )
                    : ListView.builder(
                        itemCount: reports.length,
                        itemBuilder: (context, index) {
                          final SafetyReport report = reports[index];

                          return SafetyReportItem(
                            report: report,
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: currentPage > 1
                          ? () {
                              ref
                                  .read(
                                    safetyReportsCurrentPageProvider.notifier,
                                  )
                                  .state = currentPage - 1;
                            }
                          : null,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Text(
                      'Page $currentPage of $totalPages',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: currentPage < totalPages
                          ? () {
                              ref
                                  .read(
                                    safetyReportsCurrentPageProvider.notifier,
                                  )
                                  .state = currentPage + 1;
                            }
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}