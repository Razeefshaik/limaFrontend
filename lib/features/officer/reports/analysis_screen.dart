import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/shared_widgets/info_card.dart';
import 'package:lima/features/officer/reports/individual_stats_view.dart';
import 'package:lima/features/officer/reports/period_search_view.dart';

import '../../../core/providers/auth_provider.dart';
import 'add_legacy_leave_screen.dart';
import 'individual_history_screen.dart';
import 'leave_completion_screen.dart';
import 'leave_overdue_screen.dart';

class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userRank = ref.watch(authProvider).rank;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(8.0),
        children: [

          _buildActionCard(
            context: context,
            icon: Icons.person_search_outlined,
            title: 'Individual Leave Stats',
            subtitle: 'View and sort annual leave balances for each subordinate.',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const IndividualStatsView()));
            },
          ), _buildActionCard(
            context: context,
            icon: Icons.event_busy_outlined,
            title: 'Last leave taken summary',
            subtitle: 'Find personnel who have not taken leave recently.',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaveOverdueScreen()));
            },
          ),
          _buildActionCard(
            context: context,
            icon: Icons.check_circle_outline,
            title: 'Leave Completion Report',
            subtitle: 'Find subordinates who have completed N days of leave this year.',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaveCompletionScreen()));
            },
          ),
          _buildActionCard(
            context: context,
            icon: Icons.find_in_page_outlined,
            title: 'Individual Leave History',
            subtitle: 'Search for a subordinate by ID to view their complete leave history.',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const IndividualHistoryScreen()));
            },
          ),
          _buildActionCard(
            context: context,
            icon: Icons.calendar_view_week_outlined,
            title: 'Leaves in Period',
            subtitle: 'Search for leaves taken by subordinates in the last N days.',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PeriodSearchView()));
            },
          ),


        ],
      ),
    );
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