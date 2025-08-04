import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/features/auth/login_screen.dart';
import 'package:lima/features/officer/officer_dashboard_screen.dart';
import 'package:lima/features/soldier/soldier_dashboard_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isLoading) {
      return const Scaffold( body: Center(child: CircularProgressIndicator()), );
    }

    if (authState.isAuthenticated) {
      final rank = authState.rank; // Use rank
      if (rank == 'CO' || rank == 'BC' || rank == 'JCO') {
        return const OfficerDashboardScreen();
      }
      if (rank == 'OR') {
        return const SoldierDashboardScreen();
      }
    }

    return const LoginScreen();
  }
}