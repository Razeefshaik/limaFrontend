import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/health_report.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';
import 'package:fl_chart/fl_chart.dart';

class UnitHealthScreen extends ConsumerWidget {
  const UnitHealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This provider is not part of the final design, you would need to re-add it
    // to data_providers.dart if you want to use this screen.
    // final unitHealthReportsProvider = FutureProvider...

    // For now, let's assume a placeholder for the provider
    final healthReportsAsync = ref.watch(onLeaveHealthProvider); // Using a similar provider as a placeholder

    return Scaffold(
      // This screen is not part of the main navigation, so an AppBar is needed
      appBar: AppBar(
        title: const Text('Unit Health (Old Screen)'),
      ),
      body: healthReportsAsync.when(
        data: (summary) {
          // This screen was designed to work with List<HealthReport>, not the new summary object.
          // The logic below is an adaptation and may not fully represent what you want.
          final reports = summary.onLeavePersonnel.map((p) => p.latestHealthReport).where((r) => r != null).cast<HealthReport>().toList();

          final fitCount = reports.where((r) => r.status == HealthStatus.FIT).length;
          final unfitCount = reports.where((r) => r.status == HealthStatus.UNFIT).length;
          //final lightDutyCount = reports.where((r) => r.status == HealthStatus.LIGHT_DUTY).length;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(onLeaveHealthProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text('Unit Health Summary', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 24),
                SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(value: fitCount.toDouble(), title: '$fitCount FIT', color: Colors.green, radius: 80),
                        PieChartSectionData(value: unfitCount.toDouble(), title: '$unfitCount UNFIT', color: Colors.red, radius: 80),
                       // PieChartSectionData(value: lightDutyCount.toDouble(), title: '$lightDutyCount LIGHT', color: Colors.orange, radius: 80),
                      ],
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text('All Reports from On-Leave Personnel', style: Theme.of(context).textTheme.headlineSmall),
                ...reports.map((report) => InfoCard(
                  child: ListTile(
                    title: Text('ID: ${report.armyId}'),
                    subtitle: Text(report.symptoms ?? 'No remarks.'),
                    trailing: Chip(
                      // --- THIS IS THE FIX ---
                      label: Text(report.status.toString().split('.').last.replaceAll('_', ' ')),
                      backgroundColor: report.status == HealthStatus.FIT ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                    ),
                  ),
                )),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}