import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lima/core/models/health_report.dart';
import 'package:lima/core/models/on_leave_health.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class OnLeaveView extends ConsumerWidget {
  const OnLeaveView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(onLeaveHealthProvider);
    final formatter = DateFormat('dd MMM');

    return Scaffold(
      body: summaryAsync.when(
        data: (summary) {
          return RefreshIndicator(
            onRefresh: () => ref.refresh(onLeaveHealthProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total On Leave', summary.totalOnLeave.toString(), Colors.blue)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('Fit Today', summary.fitToday.toString(), Colors.green)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('Not Fit Today', summary.notFitToday.toString(), Colors.red)),
                  ],
                ),
                const SizedBox(height: 24),
                if (summary.onLeavePersonnel.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(32.0), child: Text('All personnel are on duty.')))
                else
                  ...summary.onLeavePersonnel.map((person) => InfoCard(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(person.soldier.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                Text('ID: ${person.soldier.armyId} | Bty: ${person.soldier.bty.toString().split('.').last}'),
                                const SizedBox(height: 4),
                                Text('Leave: ${formatter.format(person.currentLeave.fromDate)} - ${formatter.format(person.currentLeave.toDate)}'),
                              ],
                            ),
                          ),
                          _buildHealthStatusChip(person.latestHealthReport),
                        ],
                      ),
                    ),
                  )),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(err.toString())),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      color: color.withOpacity(0.8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthStatusChip(HealthReport? report) {
    if (report == null) {
      return const Chip(label: Text('Not Reported'), backgroundColor: Colors.grey);
    }
    if (report.status == HealthStatus.FIT) {
      return Chip(label: Text(report.status.toString().split('.').last), backgroundColor: Colors.green);
    } else {
      return Chip(label: Text(report.status.toString().split('.').last), backgroundColor: Colors.red);
    }
  }
}