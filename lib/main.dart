import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/theme/app_theme.dart';
import 'package:lima/utils/auth_gate.dart';

void main() {
  runApp(
    // Wrap the entire app in a ProviderScope for Riverpod
    const ProviderScope(
      child: ArmyApp(),
    ),
  );
}

class ArmyApp extends StatelessWidget {
  const ArmyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sentinel Monitor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme, // Apply our modern, dark theme
      home: const AuthGate(),
    );
  }
}