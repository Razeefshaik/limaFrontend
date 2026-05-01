import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lima/core/models/health_report.dart';
import 'package:lima/core/models/leave_request.dart';
import 'package:lima/core/models/on_leave_health.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class OnLeaveView extends ConsumerWidget {
  const OnLeaveView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(onLeaveHealthProvider);

    return Scaffold(
      body: summaryAsync.when(
        data: (summary) {
          final fitPersonnel = summary.onLeavePersonnel
              .where((p) => p.latestHealthReport?.status == HealthStatus.FIT)
              .toList();

          final notFitOrNotReportedPersonnel = summary.onLeavePersonnel
              .where((p) => p.latestHealthReport?.status != HealthStatus.FIT)
              .toList();

          return RefreshIndicator(
            onRefresh: () => ref.refresh(onLeaveHealthProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Total On Leave', summary.totalOnLeave.toString(), Colors.blue)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('Fit Today', summary.fitToday.toString(), Colors.green)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('Not Fit Today', summary.notFitToday.toString(), Colors.red)),
                  ],
                ),
                const SizedBox(height: 24),
                _buildPersonnelSection(
                  context,
                  ref, // Pass ref down
                  title: 'Fit Personnel (${fitPersonnel.length})',
                  personnelList: fitPersonnel,
                ),
                const SizedBox(height: 24),
                _buildPersonnelSection(
                  context,
                  ref, // Pass ref down
                  title: 'Not Fit / Not Reported (${notFitOrNotReportedPersonnel.length})',
                  personnelList: notFitOrNotReportedPersonnel,
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(err.toString())),
      ),
    );
  }

  // --- THIS WIDGET IS UPDATED ---
  Widget _buildPersonnelSection(BuildContext context, WidgetRef ref, {required String title, required List<OnLeavePersonnel> personnelList}) {
    final formatter = DateFormat('dd MMM');
    final userRank = ref.watch(authProvider).rank;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        if (personnelList.isEmpty)
          const InfoCard(child: Center(child: Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('None'),
          ))),
        ...personnelList.map((person) => InfoCard(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Text(person.soldier.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ID: ${person.soldier.armyId} | Bty: ${person.soldier.bty.toString().split('.').last}'),
                const SizedBox(height: 4),
                Text('Leave: ${formatter.format(person.currentLeave.fromDate)} - ${formatter.format(person.currentLeave.toDate)}'),
                if (person.latestHealthReport?.symptoms != null && person.latestHealthReport!.symptoms!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Reason: ${person.latestHealthReport!.symptoms!}', style: TextStyle(color: Colors.red.shade300, fontStyle: FontStyle.italic)),
                ]
              ],
            ),
            // --- THIS IS THE NEW CODE ---
            trailing: (userRank == 'KNIGHT' || userRank == 'QUEEN')
                ? PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'modify') {
                  _showModifyLeaveDialog(context, ref, person.currentLeave);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'modify', child: Text('Modify Leave')),
              ],
            )
                : _buildHealthStatusChip(person.latestHealthReport), // Show chip if no menu
          ),
        )),
      ],
    );
  }

  // --- THIS IS THE NEW DIALOG METHOD ---
  void _showModifyLeaveDialog(BuildContext context, WidgetRef ref, LeaveRequest leave) {
    DateTime newDate = leave.toDate;
    final remarksController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modify Leave End Date'),
        content: Form(
          key: formKey,
          child: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Current End Date: ${DateFormat('dd MMM yyyy').format(leave.toDate)}'),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Select New End Date'),
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: newDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2101),
                        );
                        if (pickedDate != null) {
                          setState(() {
                            newDate = pickedDate;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Text('New Date: ${DateFormat('dd MMM yyyy').format(newDate)}'),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: remarksController,
                      decoration: const InputDecoration(labelText: 'Reason for Modification'),
                      validator: (val) => (val == null || val.isEmpty) ? 'Reason is required.' : null,
                    ),
                  ],
                );
              }
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (formKey.currentState?.validate() == true) {
              try {
                await ref.read(apiServiceProvider).modifyActiveLeave(leave.id, newDate, remarksController.text);
                Navigator.of(context).pop();
                ref.invalidate(onLeaveHealthProvider);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Leave modified successfully.'), backgroundColor: Colors.green,));
              } catch (e) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to modify leave: $e'), backgroundColor: Colors.red,));
              }
            }
          }, child: const Text('Confirm')),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      color: color.withOpacity(0.8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthStatusChip(HealthReport? report) {
    if (report == null) {
      return const Chip(label: Text('Not Reported'), backgroundColor: Colors.grey);
    }
    if (report.status == HealthStatus.FIT) {
      return Chip(label: Text(report.status.toString().split('.').last), backgroundColor: Colors.green);
    } else {
      return Chip(label: Text(report.status.toString().split('.').last), backgroundColor: Colors.red);
    }
  }
}