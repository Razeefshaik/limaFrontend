import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lima/core/models/subordinate_leave_summary.dart';
import 'package:lima/core/models/user.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class LeaveDataView extends ConsumerWidget {
  const LeaveDataView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(subordinateLeaveSummaryProvider);
    final formatter = DateFormat('dd MMM yyyy');

    return Scaffold(
      body: summaryAsync.when(
        data: (summaries) {
          if (summaries.isEmpty) {
            return const Center(child: Text('No subordinate data to display.'));
          }

          final jcos = summaries.where((s) => s.subordinate.rank == Rank.JCO).toList();
          final ors = summaries.where((s) => s.subordinate.rank == Rank.OR).toList();

          return RefreshIndicator(
            onRefresh: () => ref.refresh(subordinateLeaveSummaryProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(8.0),
              children: [
                if (jcos.isNotEmpty) ...[
                  _buildRankSection(context, 'Junior Commissioned Officers (JCOs)', jcos, formatter),
                  const SizedBox(height: 16),
                ],
                if (ors.isNotEmpty) ...[
                  _buildRankSection(context, 'Other Ranks (ORs)', ors, formatter),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(err.toString())),
      ),
    );
  }

  Widget _buildRankSection(BuildContext context, String title, List<SubordinateLeaveSummary> summaries, DateFormat formatter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        ...summaries.map((summary) => InfoCard(
          child: ListTile(
            title: Text(summary.subordinate.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Army ID: ${summary.subordinate.armyId} | Bty: ${summary.subordinate.bty.toString().split('.').last}'),
                const SizedBox(height: 4),
                Text('Total Leaves Approved: ${summary.totalLeavesTaken}'),
                Text('Last Leave Ended: ${summary.lastLeaveEndDate != null ? formatter.format(summary.lastLeaveEndDate!) : 'N/A'}'),
              ],
            ),
            trailing: summary.isCurrentlyOnLeave
                ? Chip(label: const Text('ON LEAVE'), backgroundColor: Colors.green.withOpacity(0.2))
                : null,
          ),
        )),
      ],
    );
  }
}