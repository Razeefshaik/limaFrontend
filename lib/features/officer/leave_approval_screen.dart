import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lima/core/models/leave_request.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class LeaveApprovalScreen extends ConsumerStatefulWidget {
  const LeaveApprovalScreen({super.key});

  @override
  ConsumerState<LeaveApprovalScreen> createState() => _LeaveApprovalScreenState();
}

class _LeaveApprovalScreenState extends ConsumerState<LeaveApprovalScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(text: 'Pending'),
          Tab(text: 'Approved'),
          Tab(text: 'Rejected'),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _PendingLeavesView(),
          _FinalizedLeavesView(status: LeaveStatus.APPROVED),
          _FinalizedLeavesView(status: LeaveStatus.REJECTED),
        ],
      ),
    );
  }
}

class _PendingLeavesView extends ConsumerWidget {
  const _PendingLeavesView();

  // Updated methods to accept remarks
  void _approve(BuildContext context, WidgetRef ref, int leaveId, String remarks) async {
    try {
      await ref.read(apiServiceProvider).approveLeave(leaveId, remarks);
      ref.invalidate(pendingLeavesForMeProvider);
      ref.invalidate(allLeaveRequestsProvider);
      ref.invalidate(finalizedLeavesForMyTeamProvider);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
    }
  }

  void _reject(BuildContext context, WidgetRef ref, int leaveId, String remarks) async {
    try {
      await ref.read(apiServiceProvider).rejectLeave(leaveId, remarks);
      ref.invalidate(pendingLeavesForMeProvider);
      ref.invalidate(allLeaveRequestsProvider);
      ref.invalidate(finalizedLeavesForMyTeamProvider);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red));
    }
  }

  // New helper method to show the dialog
  void _showActionDialog(BuildContext context, WidgetRef ref, int leaveId, bool isApproving) {
    final remarksController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isApproving ? 'Approve Leave' : 'Reject Leave'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: remarksController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Remarks (Optional for Approve)',
              hintText: isApproving ? 'e.g., Report back by 1800 hrs.' : 'Reason for rejection...',
            ),
            validator: (value) {
              if (!isApproving && (value == null || value.trim().isEmpty)) {
                return 'Remarks are required for rejection.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                final remarks = remarksController.text;
                Navigator.of(context).pop();
                if (isApproving) {
                  _approve(context, ref, leaveId, remarks);
                } else {
                  _reject(context, ref, leaveId, remarks);
                }
              }
            },
            child: Text(isApproving ? 'Approve' : 'Reject'),
            style: FilledButton.styleFrom(
              backgroundColor: isApproving ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingLeavesForMeProvider);
    return pendingAsync.when(
      data: (requests) {
        if (requests.isEmpty) {
          return const Center(child: Text('No requests are pending your approval.'));
        }
        return RefreshIndicator(
          onRefresh: () => ref.refresh(pendingLeavesForMeProvider.future),
          child: _LeaveList(
            requests: requests,
            showActions: true,
            onApprove: (id) => _showActionDialog(context, ref, id, true),
            onReject: (id) => _showActionDialog(context, ref, id, false),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text(e.toString())),
    );
  }
}

class _FinalizedLeavesView extends ConsumerWidget {
  final LeaveStatus status;
  const _FinalizedLeavesView({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userRank = ref.watch(authProvider).rank;

    final bool isOverallOfficer = (userRank == 'KING' || userRank == 'QUEEN' || userRank == 'ROOK');

    final providerToWatch = isOverallOfficer
        ? allLeaveRequestsProvider
        : finalizedLeavesForMyTeamProvider;

    final asyncData = ref.watch(providerToWatch);

    return asyncData.when(
      data: (requests) {
        final filteredList = requests.where((r) => r.status == status).toList();
        if (filteredList.isEmpty) {
          return Center(child: Text('No ${status.toString().split('.').last.toLowerCase()} requests found.'));
        }
        return RefreshIndicator(
          onRefresh: () => ref.refresh(providerToWatch.future),
          child: _LeaveList(requests: filteredList),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text(e.toString())),
    );
  }
}

class _LeaveList extends StatelessWidget {
  final List<LeaveRequest> requests;
  final bool showActions;
  final Function(int)? onApprove;
  final Function(int)? onReject;

  const _LeaveList({ required this.requests, this.showActions = false, this.onApprove, this.onReject });

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM');
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(request.user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('User ID: ${request.user.armyId} | Team: ${request.user.bty.toString().split('.').last}'),
              const SizedBox(height: 8),
              Chip(label: Text('${formatter.format(request.fromDate)} - ${formatter.format(request.toDate)}')),
              const Divider(height: 24),
              Text(request.reason),
              if (showActions) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => onReject!(request.id), child: const Text('Reject', style: TextStyle(color: Colors.redAccent))),
                    const SizedBox(width: 8),
                    ElevatedButton(onPressed: () => onApprove!(request.id), child: const Text('Approve'))
                  ],
                )
              ],
            ],
          ),
        );
      },
    );
  }
}