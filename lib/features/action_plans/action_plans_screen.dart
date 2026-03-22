import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connectivity_provider.dart';
import 'action_plan.dart';
import 'action_plan_item.dart';
import 'action_plans_provider.dart';

class ActionPlansScreen extends ConsumerWidget {
  const ActionPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(actionPlansProvider);
    final currentPage = ref.watch(actionPlansCurrentPageProvider);
    final totalPages = ref.watch(actionPlansTotalPagesProvider);
    final selectedStatus = ref.watch(actionPlansStatusFilterProvider);
    final isOfflineAsync = ref.watch(isOfflineProvider);

    final isOffline = isOfflineAsync.maybeWhen(
      data: (value) => value,
      orElse: () => false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Action Plans'),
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
      body: plansAsync.when(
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
                        ref.invalidate(actionPlansProvider);
                      },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (plans) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonFormField<String?>(
                    value: selectedStatus,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                    ),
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
                        value: 'IN_PROGRESS',
                        child: Text('IN_PROGRESS'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'COMPLETED',
                        child: Text('COMPLETED'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'VERIFIED',
                        child: Text('VERIFIED'),
                      ),
                    ],
                    onChanged: (value) {
                      ref.read(actionPlansCurrentPageProvider.notifier).state = 1;
                      ref.read(actionPlansStatusFilterProvider.notifier).state =
                          value;
                    },
                  ),
                ),
              ),
              Expanded(
                child: plans.isEmpty
                    ? const Center(
                        child: Text('No action plans found'),
                      )
                    : ListView.builder(
                        itemCount: plans.length,
                        itemBuilder: (context, index) {
                          final ActionPlan plan = plans[index];

                          return ActionPlanItem(
                            plan: plan,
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
                                  .read(actionPlansCurrentPageProvider.notifier)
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
                                  .read(actionPlansCurrentPageProvider.notifier)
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