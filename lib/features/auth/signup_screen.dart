import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/user.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';

import '../../core/theme/app_theme.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _armyIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _secretKeyController = TextEditingController();

  Rank _selectedRank = Rank.PAWN_SIPAHI;
  Bty _selectedBty = Bty.P;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _armyIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _secretKeyController.dispose();
    super.dispose();
  }

  void _onSignupPressed() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() != true) return;
    setState(() { _isLoading = true; });

    try {
      final success = await ref.read(authProvider.notifier).signup(
        name: _nameController.text,
        email: _emailController.text,
        armyId: _armyIdController.text,
        password: _passwordController.text,
        rank: _selectedRank,
        bty: _selectedRank == Rank.KING ? Bty.OC : _selectedBty,
        secretKey: [Rank.KING, Rank.QUEEN, Rank.KNIGHT].contains(_selectedRank)
            ? _secretKeyController.text
            : null,
      );

      if (success && mounted) {
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Success'),
            content: const Text('Registration successful. Please log in.'),
            actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
          ),
        );
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) { setState(() { _isLoading = false; }); }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (_, state) {
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!), backgroundColor: Colors.redAccent));
        ref.read(authProvider.notifier).clearError();
      }
    });
    bool showBtySelector = ![Rank.KING, Rank.QUEEN].contains(_selectedRank);
    bool showSecretKey = [Rank.KING, Rank.QUEEN, Rank.KNIGHT, Rank.ROOK].contains(_selectedRank);
    String secretKeyLabel = "${_selectedRank.toString().split('.').last} Secret Key";

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Full Name'), validator: (val) => val!.isEmpty ? 'Required' : null),
                        const SizedBox(height: 20),
                        TextFormField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email'), validator: (val) => val!.isEmpty || !val.contains('@') ? 'Invalid email' : null),
                        const SizedBox(height: 20),
                        TextFormField(controller: _armyIdController, decoration: const InputDecoration(labelText: 'User ID'), validator: (val) => val!.isEmpty ? 'Required' : null),
                        const SizedBox(height: 20),
                        TextFormField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password'), validator: (val) => val!.length < 6 ? 'Min 6 characters' : null),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Re-enter Password'),
                          validator: (val) {
                            if (val!.isEmpty) return 'Please re-enter password';
                            if (val != _passwordController.text) return 'Passwords do not match';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<Rank>(
                          value: _selectedRank,
                          decoration: const InputDecoration(labelText: 'Select Role'),
                          items: Rank.values.map((rank) => DropdownMenuItem(value: rank, child: Text(rank.toString().split('.').last))).toList(),
                          onChanged: (value) {
                            if(value != null) setState(() => _selectedRank = value);
                          },
                        ),
                        if (showBtySelector) ...[
                          const SizedBox(height: 20),
                          DropdownButtonFormField<Bty>(
                            value: _selectedBty,
                            decoration: const InputDecoration(labelText: 'Select Team'),
                            items: Bty.values.where((bty) => bty != Bty.OC).map((bty) => DropdownMenuItem(value: bty, child: Text(bty.toString().split('.').last))).toList(),
                            onChanged: (value) {
                              if(value != null) setState(() => _selectedBty = value);
                            },
                          ),
                        ],
                        if (showSecretKey) ...[
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _secretKeyController,
                            decoration: InputDecoration(labelText: secretKeyLabel),
                            validator: (val) => val!.isEmpty ? 'Secret Key is required' : null,
                          ),
                        ],
                        const SizedBox(height: 32),
                        CustomButton(text: 'Register', onPressed: _isLoading ? null : _onSignupPressed, isLoading: _isLoading)
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _buildBrandingFooter(),
          ],
        ),
      ),
    );
  }
  // --- THIS WIDGET IS UPDATED ---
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
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Expanded(child: Divider(color: AppTheme.surface)),
        ],
      ),
    );
  }
}
