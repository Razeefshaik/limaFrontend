import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/leave_request.dart';
import 'package:lima/core/models/user.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';
import 'package:lima/core/shared_widgets/info_card.dart';
import 'package:intl/intl.dart';

// A new provider for this screen's search
final individualHistoryProvider = FutureProvider.autoDispose.family<List<LeaveRequest>, String>((ref, armyId) {
  if (armyId.isEmpty) return []; // Don't fetch if search is empty
  final apiService = ref.watch(apiServiceProvider);
  return apiService.getLeaveHistoryForSubordinate(armyId);
});

class IndividualHistoryScreen extends ConsumerStatefulWidget {
  const IndividualHistoryScreen({super.key});

  @override
  ConsumerState<IndividualHistoryScreen> createState() => _IndividualHistoryScreenState();
}

class _IndividualHistoryScreenState extends ConsumerState<IndividualHistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(individualHistoryProvider(_searchQuery));

    return Scaffold(
      appBar: AppBar(title: const Text('Individual Leave History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search by User ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                CustomButton(
                  text: 'Search',
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    setState(() {
                      _searchQuery = _searchController.text.trim();
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: resultsAsync.when(
              data: (results) {
                if (_searchQuery.isEmpty) {
                  return const Center(child: Text('Enter a subordinate\'s User ID to see their leave history.'));
                }
                if (results.isEmpty) {
                  return const Center(child: Text('No leave records found for this user.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final leave = results[index];
                    return _buildLeaveCard(context, leave);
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

  // This is the re-usable card logic from MyLeavesScreen
  Widget _buildLeaveCard(BuildContext context, LeaveRequest leave) {
    final formatter = DateFormat('dd MMM yyyy');
    return InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${formatter.format(leave.fromDate)} - ${formatter.format(leave.toDate)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Chip(label: Text('${leave.duration} Days')),
            ],
          ),
          Text(
            'Applied on: ${formatter.format(leave.dateApplied)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text('Reason: ${leave.reason}'),
          Text('Location: ${leave.location}'),
          if (leave.remarks != null && leave.remarks!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade700),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Officer Remarks:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(leave.remarks!),
                ],
              ),
            ),
          ],
          const Divider(height: 24),
          Text('Approval Status', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _buildApprovalTracker(leave, leave.user.rank),
        ],
      ),
    );
  }

  Widget _buildApprovalTracker(LeaveRequest leave, Rank applicantRank) {
    List<Widget> steps = [];

    switch(applicantRank) {
      case Rank.PAWN_SIPAHI:
        steps.add(_ApprovalStep(title: 'Bishop Approval', isApproved: leave.approvedByBishop, isPending: leave.pendingWithRank == Rank.BISHOP));
        steps.add(_ApprovalStep(title: 'Knight Approval', isApproved: leave.approvedByKnight, isPending: leave.pendingWithRank == Rank.KNIGHT));
        break;
      case Rank.BISHOP:
        steps.add(_ApprovalStep(title: 'Knight Approval', isApproved: leave.approvedByKnight, isPending: leave.pendingWithRank == Rank.KNIGHT));
        break;
      case Rank.ROOK:
        steps.add(_ApprovalStep(title: 'Knight Approval', isApproved: leave.approvedByKnight, isPending: leave.pendingWithRank == Rank.KNIGHT));
        steps.add(_ApprovalStep(title: 'Queen Approval', isApproved: leave.approvedByQueen, isPending: leave.pendingWithRank == Rank.QUEEN));
        steps.add(_ApprovalStep(title: 'King Approval', isApproved: leave.approvedByKing, isPending: leave.pendingWithRank == Rank.KING));
        break;
      case Rank.KNIGHT:
        steps.add(_ApprovalStep(title: 'Queen Approval', isApproved: leave.approvedByQueen, isPending: leave.pendingWithRank == Rank.QUEEN));
        steps.add(_ApprovalStep(title: 'King Approval', isApproved: leave.approvedByKing, isPending: leave.pendingWithRank == Rank.KING));
        break;
      case Rank.QUEEN:
        steps.add(_ApprovalStep(title: 'King Approval', isApproved: leave.approvedByKing, isPending: leave.pendingWithRank == Rank.KING));
        break;
      case Rank.KING:
        break;
    }

    if (leave.status == LeaveStatus.REJECTED) {
      return const _ApprovalStep(title: 'Request Status', isRejected: true);
    }
    if (leave.status == LeaveStatus.APPROVED) {
      return const _ApprovalStep(title: 'Leave Approved', isApproved: true);
    }

    return Column(children: steps);
  }
}

class _ApprovalStep extends StatelessWidget {
  final String title;
  final bool isApproved;
  final bool isPending;
  final bool isRejected;

  const _ApprovalStep({ required this.title, this.isApproved = false, this.isPending = false, this.isRejected = false, });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    String statusText;

    if (isApproved) {
      icon = Icons.check_circle; color = Colors.green; statusText = 'Approved';
    } else if (isRejected) {
      icon = Icons.cancel; color = Colors.red; statusText = 'Rejected';
    } else if (isPending) {
      icon = Icons.hourglass_top_rounded; color = Colors.orange; statusText = 'Pending';
    } else {
      icon = Icons.circle_outlined; color = Colors.grey; statusText = 'Queued';
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(title),
      trailing: Text(statusText, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}