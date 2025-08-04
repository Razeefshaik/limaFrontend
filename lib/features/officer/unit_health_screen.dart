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
    final healthReportsAsync = ref.watch(unitHealthReportsProvider);

    return Scaffold(
      body: healthReportsAsync.when(
        data: (reports) {
          final fitCount = reports.where((r) => r.status == HealthStatus.FIT).length;
          final unfitCount = reports.where((r) => r.status == HealthStatus.UNFIT).length;
          final lightDutyCount = reports.where((r) => r.status == HealthStatus.LIGHT_DUTY).length;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(unitHealthReportsProvider.future),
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
                        PieChartSectionData(value: lightDutyCount.toDouble(), title: '$lightDutyCount LIGHT', color: Colors.orange, radius: 80),
                      ],
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text('All Reports', style: Theme.of(context).textTheme.headlineSmall),
                ...reports.map((report) => InfoCard(
                  child: ListTile(
                    title: Text('ID: ${report.armyId}'),
                    subtitle: Text(report.symptoms ?? 'No remarks.'),
                    trailing: Chip(
                      label: Text(report.status.name.replaceAll('_', ' ')),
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