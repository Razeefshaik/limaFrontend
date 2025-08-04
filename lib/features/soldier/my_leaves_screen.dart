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
            return Center(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(myLeaveHistoryProvider.future),
                child: ListView(
                  children: const [Center(child: Text('You have no leave requests.'))],
                ),
              ),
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
                      Text(
                        '${formatter.format(leave.fromDate)} - ${formatter.format(leave.toDate)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text('Reason: ${leave.reason}'),
                      const Divider(height: 24),
                      Text('Approval Status', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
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

    // Build the chain of command based on the applicant's rank
    if (applicantRank == Rank.OR) {
      steps.add(_ApprovalStep(title: 'JCO Approval', isApproved: leave.approvedByJCO, isPending: leave.pendingWithRank == Rank.JCO));
    }
    if (applicantRank == Rank.OR || applicantRank == Rank.JCO) {
      steps.add(_ApprovalStep(title: 'BC Approval', isApproved: leave.approvedByBC, isPending: leave.pendingWithRank == Rank.BC));
    }
    if (applicantRank != Rank.CO) {
      steps.add(_ApprovalStep(title: 'CO Approval', isApproved: leave.approvedByCO, isPending: leave.pendingWithRank == Rank.CO));
    }

    if (leave.status == LeaveStatus.REJECTED) {
      return const _ApprovalStep(title: 'Request Status', isRejected: true);
    }
    if (leave.status == LeaveStatus.APPROVED) {
      return const _ApprovalStep(title: 'Request Status', isApproved: true);
    }

    return Column(children: steps);
  }
}

class _ApprovalStep extends StatelessWidget {
  final String title;
  final bool isApproved;
  final bool isPending;
  final bool isRejected;

  const _ApprovalStep({
    required this.title,
    this.isApproved = false,
    this.isPending = false,
    this.isRejected = false,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    String statusText;

    if (isApproved) {
      icon = Icons.check_circle;
      color = Colors.green;
      statusText = 'Approved';
    } else if (isRejected) {
      icon = Icons.cancel;
      color = Colors.red;
      statusText = 'Rejected';
    } else if (isPending) {
      icon = Icons.hourglass_top_rounded;
      color = Colors.orange;
      statusText = 'Pending';
    } else {
      icon = Icons.circle_outlined;
      color = Colors.grey;
      statusText = 'Queued';
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(title),
      trailing: Text(statusText, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}