import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/individual_leave_stats.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

enum SortMetric { name, daysTaken, daysRemaining }
enum SortOrder { asc, desc }

class IndividualStatsView extends ConsumerStatefulWidget {
  const IndividualStatsView({super.key});

  @override
  ConsumerState<IndividualStatsView> createState() => _IndividualStatsViewState();
}

class _IndividualStatsViewState extends ConsumerState<IndividualStatsView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  SortMetric _sortMetric = SortMetric.name;
  SortOrder _sortOrder = SortOrder.asc;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(individualLeaveStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Individual Leave Stats')),
      body: statsAsync.when(
        data: (allStats) {
          final processedStats = allStats.where((stat) {
            return stat.subordinate.name.toLowerCase().contains(_searchQuery) ||
                stat.subordinate.armyId.toLowerCase().contains(_searchQuery);
          }).toList()
            ..sort((a, b) {
              int comparison;
              switch (_sortMetric) {
                case SortMetric.daysTaken:
                  comparison = a.totalLeaveDaysTakenThisYear.compareTo(b.totalLeaveDaysTakenThisYear);
                  break;
                case SortMetric.daysRemaining:
                  comparison = a.leaveDaysRemainingThisYear.compareTo(b.leaveDaysRemainingThisYear);
                  break;
                default:
                  comparison = a.subordinate.name.compareTo(b.subordinate.name);
              }
              return _sortOrder == SortOrder.asc ? comparison : -comparison;
            });

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search by Name or User ID',
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(icon: const Icon(Icons.clear), onPressed: () => _searchController.clear())
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: SegmentedButton<SortMetric>(
                            segments: const [
                              ButtonSegment(value: SortMetric.daysTaken, label: Text('Taken'), icon: Icon(Icons.arrow_downward)),
                              ButtonSegment(value: SortMetric.daysRemaining, label: Text('Left'), icon: Icon(Icons.arrow_upward)),
                            ],
                            selected: {_sortMetric},
                            onSelectionChanged: (newSelection) {
                              if (newSelection.isNotEmpty) setState(() => _sortMetric = newSelection.first);
                            },
                          ),
                        ),
                        Row(
                          children: [
                            const Text('Order:'),
                            IconButton(
                              icon: Icon(_sortOrder == SortOrder.asc ? Icons.arrow_upward : Icons.arrow_downward),
                              tooltip: _sortOrder == SortOrder.asc ? 'Ascending' : 'Descending',
                              onPressed: () {
                                setState(() => _sortOrder = _sortOrder == SortOrder.asc ? SortOrder.desc : SortOrder.asc);
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(individualLeaveStatsProvider.future),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 8.0),
                    itemCount: processedStats.length,
                    itemBuilder: (context, index) {
                      final stat = processedStats[index];
                      double leaveFraction = stat.totalLeaveDaysTakenThisYear / stat.maxLeaveDaysPerYear;
                      return InfoCard(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(stat.subordinate.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text('User ID: ${stat.subordinate.armyId} | Role: ${stat.subordinate.rank.toString().split('.').last}'),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: leaveFraction,
                                backgroundColor: Colors.grey.shade700,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    leaveFraction > 0.8 ? Colors.redAccent : leaveFraction > 0.5 ? Colors.orangeAccent : Colors.green),
                                minHeight: 6, borderRadius: BorderRadius.circular(3),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Taken: ${stat.totalLeaveDaysTakenThisYear} days'),
                                  Text('Remaining: ${stat.leaveDaysRemainingThisYear} days'),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(err.toString())),
      ),
    );
  }
}