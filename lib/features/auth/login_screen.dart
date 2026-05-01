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

    ref.listen<AuthState>(authProvider, (_, state) {
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.error!),
            backgroundColor: Colors.redAccent,
          ),
        );
        ref.read(authProvider.notifier).clearError();
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column( // Main column for form and branding
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.shield_outlined, size: 80, color: AppTheme.primary),
                        const SizedBox(height: 16),
                        const Text('LIMA', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),

                        TextField(controller: armyIdController, decoration: const InputDecoration(labelText: 'User ID', prefixIcon: Icon(Icons.person_outline))),
                        const SizedBox(height: 20),
                        TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline))),
                        const SizedBox(height: 32),
                        authState.isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                          onPressed: () { authNotifier.login(armyIdController.text, passwordController.text); },
                          child: const Text('LOGIN'),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())); },
                          child: Text("Don't have an account? Register", style: TextStyle(color: Theme.of(context).primaryColor)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildBrandingFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
Widget _buildBrandingFooter() {
  return Padding(
    // Increased vertical padding to shift it up
    padding: const EdgeInsets.symmetric(vertical: 32.0),
    child: Row(
      children: [
        const Expanded(child: Divider(color: AppTheme.surface)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "A product by WF@1982",
            style: TextStyle(
              // Using the new brand color and bold font
              color: AppTheme.brandGold.withOpacity(0.8),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppTheme.surface)),
      ],
    ),
  );
}