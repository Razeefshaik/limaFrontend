import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/core/theme/app_theme.dart';
import 'package:lima/features/auth/signup_screen.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final armyIdController = TextEditingController();
    final passwordController = TextEditingController();
    final authState = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);

    // Show error message if present
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (authState.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authState.error!),
            backgroundColor: Colors.redAccent,
          ),
        );
        // Clear the error after showing it
        ref.read(authProvider.notifier).clearError();
      }
    });

    ref.listen<AuthState>(authProvider, (_, state) {
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error!),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon( Icons.shield_outlined, size: 80, color: AppTheme.primary, ),
                const SizedBox(height: 16),
                const Text( 'LIMA', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold), ),
                const SizedBox(height: 8),
                const Text( 'Indian Army', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppTheme.textSecondary), ),
                const SizedBox(height: 48),
                TextField( controller: armyIdController, decoration: const InputDecoration( labelText: 'Service Number', prefixIcon: Icon(Icons.person_outline), ), ),
                const SizedBox(height: 20),
                TextField( controller: passwordController, obscureText: true, decoration: const InputDecoration( labelText: 'Password', prefixIcon: Icon(Icons.lock_outline), ), ),
                const SizedBox(height: 32),
                authState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  onPressed: () { authNotifier.login( armyIdController.text, passwordController.text, ); },
                  child: const Text('LOGIN'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () { Navigator.push( context, MaterialPageRoute(builder: (_) => const SignupScreen()), ); },
                  child: Text( "Don't have an account? Register", style: TextStyle(color: Theme.of(context).primaryColor), ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
