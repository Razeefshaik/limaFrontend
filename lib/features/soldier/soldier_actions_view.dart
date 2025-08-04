import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';
import 'package:lima/features/soldier/health_report_form.dart';
import 'package:lima/features/soldier/leave_request_form.dart';
import 'package:lima/features/soldier/my_leaves_screen.dart';

class SoldierActionsView extends ConsumerWidget {
  const SoldierActionsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(isOnLeaveProvider.future),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text( 'Personal Actions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
          ),
          _buildActionCard(
            context: context,
            icon: Icons.flight_takeoff,
            title: 'Request My Leave',
            subtitle: 'Submit a new leave request for yourself.',
            onTap: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaveRequestFormScreen())); },
          ),
          _buildActionCard(
            context: context,
            icon: Icons.history,
            title: 'View My Leave History',
            subtitle: 'Check the status of your personal leave requests.',
            onTap: () { Navigator.push( context, MaterialPageRoute(builder: (_) => const MyLeavesScreen())); },
          ),
          Consumer(
            builder: (context, ref, child) {
              final isOnLeaveAsync = ref.watch(isOnLeaveProvider);
              return isOnLeaveAsync.when(
                data: (onLeave) {
                  if (onLeave) {
                    return _buildActionCard(
                      context: context,
                      icon: Icons.healing_outlined,
                      title: 'Submit Health Report',
                      subtitle: 'Report your health status while on leave.',
                      onTap: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const HealthReportFormScreen())); },
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
                loading: () => const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator())),
                error: (err, stack) => const SizedBox.shrink(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({ required BuildContext context, required IconData icon, required String title, required String subtitle, required VoidCallback onTap, }) {
    return InfoCard(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        leading: Icon(icon, size: 40, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}