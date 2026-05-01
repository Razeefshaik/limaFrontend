import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/individual_leave_stats.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

// A new provider specifically for this screen's search results
final leaveCompletionProvider = FutureProvider.autoDispose.family<List<IndividualLeaveStats>, int>((ref, days) {
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getUsersCompletedLeave(days);
});

class LeaveCompletionScreen extends ConsumerStatefulWidget {
  const LeaveCompletionScreen({super.key});

  @override
  ConsumerState<LeaveCompletionScreen> createState() => _LeaveCompletionScreenState();
}

class _LeaveCompletionScreenState extends ConsumerState<LeaveCompletionScreen> {
  final _daysController = TextEditingController(text: '30');

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Parse the days, default to 30 if invalid
    final int searchDays = int.tryParse(_daysController.text) ?? 30;
    final resultsAsync = ref.watch(leaveCompletionProvider(searchDays));

    return Scaffold(
      appBar: AppBar(title: const Text('Leave Completion Report')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _daysController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Users with at least (days) of leave',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => setState(() {}), // Trigger a rebuild on submit
                  ),
                ),
              ],
            ),
          ),
          resultsAsync.when(
            data: (results) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Total Found: ${results.length}', style: Theme.of(context).textTheme.titleLarge),
            ),
            loading: () => const SizedBox.shrink(),
            error: (e, s) => const SizedBox.shrink(),
          ),
          Expanded(
            child: resultsAsync.when(
              data: (results) {
                if (results.isEmpty) {
                  return const Center(child: Text('No subordinates met the criteria.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final stat = results[index];
                    return InfoCard(
                      child: ListTile(
                        title: Text(stat.subordinate.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('ID: ${stat.subordinate.armyId} | Rank: ${stat.subordinate.rank.toString().split('.').last}'),
                        trailing: Chip(
                          label: Text('${stat.totalLeaveDaysTakenThisYear} Days Taken'),
                          backgroundColor: Colors.blue.withOpacity(0.2),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text(err.toString())),
            ),
          ),
        ],
      ),
    );
  }
}