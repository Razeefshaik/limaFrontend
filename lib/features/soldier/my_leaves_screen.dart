import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lima/core/models/leave_request.dart';
import 'package:lima/core/models/user.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class MyLeavesScreen extends ConsumerWidget {
  const MyLeavesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaveHistoryAsync = ref.watch(myLeaveHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Leave History')),
      body: leaveHistoryAsync.when(
        data: (leaves) {
          if (leaves.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(myLeaveHistoryProvider.future),
              child: ListView(children: const [Center(child: Padding(padding: EdgeInsets.all(16.0), child: Text('You have no leave requests.')))]),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(myLeaveHistoryProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: leaves.length,
              itemBuilder: (context, index) {
                final leave = leaves[index];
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
                      Text('AL/CL: ${leave.location}'),
                      const Divider(height: 24),
                      Text('Approval Status', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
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
                      _buildApprovalTracker(leave, leave.user.rank),
                    ],
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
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