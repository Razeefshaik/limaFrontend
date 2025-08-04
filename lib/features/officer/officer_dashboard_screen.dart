import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/features/officer/leave_approval_screen.dart';
import 'package:lima/features/officer/reports/reports_screen.dart';
import 'package:lima/features/officer/user_verification_screen.dart';
import 'package:lima/features/shared/profile_screen.dart';
import 'package:lima/features/soldier/soldier_actions_view.dart';

class OfficerDashboardScreen extends ConsumerStatefulWidget {
  const OfficerDashboardScreen({super.key});

  @override
  ConsumerState<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends ConsumerState<OfficerDashboardScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userRank = ref.watch(authProvider).rank;

    final List<Widget> finalScreens = [];
    final List<BottomNavigationBarItem> finalItems = [];
    final List<String> finalTitles = [];

    if (userRank == 'BC' || userRank == 'JCO') {
      finalScreens.add(const SoldierActionsView());
      finalItems.add(const BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'My Actions'));
      finalTitles.add('My Personal Actions');
    }

    if (userRank == 'JCO' || userRank == 'BC' || userRank == 'CO') {
      finalScreens.add(const LeaveApprovalScreen());
      finalItems.add(const BottomNavigationBarItem(icon: Icon(Icons.assignment_late_outlined), label: 'Approvals'));
      finalTitles.add('Leave Approvals');

      finalScreens.add(const ReportsScreen());
      finalItems.add(const BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), label: 'Reports'));
      finalTitles.add('Unit Reports');
    }

    if (userRank == 'CO' || userRank == 'BC') {
      finalScreens.add(const UserVerificationScreen());
      finalItems.add(const BottomNavigationBarItem(icon: Icon(Icons.verified_user_outlined), label: 'Verification'));
      finalTitles.add('Account Verification');
    }

    if (_selectedIndex >= finalItems.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(finalTitles.elementAt(_selectedIndex)),
        actions: [
          IconButton(
            tooltip: 'Profile & Logout',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
        ],
      ),
      body: Center(
        child: finalScreens.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: finalItems,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}