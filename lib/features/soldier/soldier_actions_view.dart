import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/leave_request.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';
import 'package:lima/features/officer/transfer_screen.dart';
import 'package:lima/features/soldier/health_report_form.dart';
import 'package:lima/features/soldier/leave_request_form.dart';
import 'package:lima/features/soldier/my_leaves_screen.dart';

import '../officer/reports/add_legacy_leave_screen.dart';

class SoldierActionsView extends ConsumerWidget {
  const SoldierActionsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userRank = ref.watch(authProvider).rank;
    final activeLeaveAsync = ref.watch(currentActiveLeaveProvider);
    final leaveHistoryAsync = ref.watch(myLeaveHistoryProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showConfirmationDialog(context, ref),
        backgroundColor: Colors.red.shade800,
        tooltip: 'Emergency Alert',
        child: const Icon(Icons.warning_amber_rounded, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentActiveLeaveProvider);
          ref.invalidate(myLeaveHistoryProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 80.0), // Padding for FAB
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Personal Actions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            leaveHistoryAsync.when(
              data: (leaves) {
                final hasPendingLeave = leaves.any((leave) => leave.status == LeaveStatus.PENDING);
                return _buildActionCard(
                  context: context,
                  icon: Icons.flight_takeoff,
                  title: 'Request My Leave',
                  subtitle: hasPendingLeave ? 'A request is already pending review.' : 'Submit a new leave request for yourself',
                  onTap: hasPendingLeave ? () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You can only have one pending leave request at a time.')));
                  } : () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaveRequestFormScreen()));
                  },
                );
              },
              loading: () => _buildActionCard(context: context, icon: Icons.flight_takeoff, title: 'Request My Leave', subtitle: 'Submit a new leave request for yourself.', onTap: () {}),
              error: (err, stack) => const SizedBox.shrink(),
            ),
            _buildActionCard(
              context: context,
              icon: Icons.history,
              title: 'View My Leave History',
              subtitle: 'Check the status of your personal leave requests.',
              onTap: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const MyLeavesScreen())); },
            ),
            if (userRank == 'KNIGHT')
              _buildActionCard(
                context: context,
                icon: Icons.swap_horiz,
                title: 'Transfer Personnel',
                subtitle: 'Post a subordinate to a different Bty.',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferScreen()));
                },
              ),
            if(userRank=='KNIGHT'||  userRank=='ROOK')
              _buildActionCard(
                context: context,
                icon: Icons.edit_document,
                title: 'Add Legacy Leave',
                subtitle: 'Manually enter past leave data for a newly onboarded user.',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AddLegacyLeaveScreen()));
                },
              ),
            activeLeaveAsync.when(
              data: (activeLeave) {
                if (activeLeave != null) {
                  return Column(
                    children: [
                      _buildActionCard(
                        context: context,
                        icon: Icons.healing_outlined,
                        title: 'Submit Health Report',
                        subtitle: 'Report your health status while on leave.',
                        onTap: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthReportFormScreen())); },
                      ),
                      _buildActionCard(
                        context: context,
                        icon: Icons.edit_location_alt_outlined,
                        title: 'Update Location',
                        subtitle: 'Current Location: ${activeLeave.location}',
                        onTap: () => _showUpdateLocationDialog(context, ref, activeLeave),
                      ),
                    ],
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator())),
              error: (err, stack) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateLocationDialog(BuildContext context, WidgetRef ref, LeaveRequest activeLeave) {
    final locationController = TextEditingController(text: activeLeave.location);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Leave AL/CL'),
        content: Form(
          key: formKey,
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return TextFormField(
                controller: locationController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'New AL/CL'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'AL/CL cannot be empty.';
                  }
                  return null;
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (formKey.currentState?.validate() == true) {
                try {
                  await ref.read(apiServiceProvider).updateLeaveLocation(activeLeave.id, locationController.text);
                  Navigator.of(context).pop();
                  ref.invalidate(currentActiveLeaveProvider);
                  ref.invalidate(myLeaveHistoryProvider);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('AL/CL updated successfully.'), backgroundColor: Colors.green));
                } catch (e) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update AL/CL: $e'), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showConfirmationDialog(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('EMERGENCY ALERT'),
        content: const Text('This will immediately notify your chain of command. Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade800),
            child: const Text('SEND ALERT'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await ref.read(apiServiceProvider).triggerEmergencyAlert();
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Emergency alert sent successfully.'), backgroundColor: Colors.green));
      } catch (e) {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to send alert: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Widget _buildActionCard({ required BuildContext context, required IconData icon, required String title, required String subtitle, required VoidCallback onTap, }) {
    return InfoCard(
      onTap: onTap,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        leading: Icon(icon, size: 40, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}