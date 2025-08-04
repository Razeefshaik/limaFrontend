import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/features/shared/profile_screen.dart';
import 'package:lima/features/soldier/soldier_actions_view.dart';

class SoldierDashboardScreen extends ConsumerWidget {
  const SoldierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soldier Dashboard'),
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
      body: const SoldierActionsView(),
    );
  }
}