import 'package:flutter/material.dart';
import 'package:lima/features/officer/reports/leave_analysis_view.dart';
import 'package:lima/features/officer/reports/on_leave_view.dart';
import 'package:lima/features/officer/reports/leave_data_view.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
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
          Tab(icon: Icon(Icons.groups_outlined), text: 'Leave Data'),
          Tab(icon: Icon(Icons.luggage_outlined), text: 'On Leave'),
          Tab(icon: Icon(Icons.analytics_outlined), text: 'Analysis'),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          LeaveDataView(),
          OnLeaveView(),
          LeaveAnalysisView(),
        ],
      ),
    );
  }
}
