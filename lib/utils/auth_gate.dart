import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/features/auth/login_screen.dart';
import 'package:lima/features/officer/officer_dashboard_screen.dart';
import 'package:lima/features/soldier/soldier_dashboard_screen.dart';

import '../core/providers/data_providers.dart';


Future<void> _initNotifications(WidgetRef ref) async {
  final messaging = FirebaseMessaging.instance;
  // Request permission from the user to show notifications
  await messaging.requestPermission();
  try {
    final token = await messaging.getToken();
    if (token != null) {
      // Send the token to your server to be saved
      await ref.read(apiServiceProvider).updateFcmToken(token);
      print('FCM Token sent to server: $token');
    }
  } catch (e) {
    // Silently fail if token cannot be sent, not a critical user-facing error
    print('Failed to send FCM token: $e');
  }
}

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isLoading) {
      return const Scaffold( body: Center(child: CircularProgressIndicator()), );
    }

    if (authState.isAuthenticated) {
      _initNotifications(ref);
      final rank = authState.rank; // Use rank
      if (rank == 'KING' || rank == 'QUEEN' || rank == 'ROOK' || rank == 'KNIGHT' || rank == 'BISHOP') {
        return const OfficerDashboardScreen();
      }

      // Only PAWN goes to the Soldier Dashboard
      if (rank == 'PAWN_SIPAHI') {
        return const SoldierDashboardScreen();
      }
    }

    return const LoginScreen();
  }
}