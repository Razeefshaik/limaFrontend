import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/auth_provider.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            profileAsync.when(
              data: (user) => InfoCard(
                child: Column(
                  children: [
                    _buildProfileDetailRow(Icons.person_outline, 'Name', user.name),
                    _buildProfileDetailRow(Icons.badge_outlined, 'User ID', user.armyId),
                    _buildProfileDetailRow(Icons.security_outlined, 'Role', user.rank.toString().split('.').last),
                    _buildProfileDetailRow(Icons.groups_outlined, 'Team', user.bty.toString().split('.').last),
                  ],
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Failed to load profile: $err')),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirm Logout'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Logout')),
                    ],
                  ),
                );
                if (confirm == true) {
                  ref.read(authProvider.notifier).logout();
                  if (context.mounted) Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const Spacer(), // Pushes the delete button to the bottom

// --- ADD THIS BUTTON ---
            OutlinedButton.icon(
              onPressed: () => _showDeleteConfirmationDialog(context, ref),
              icon: const Icon(Icons.delete_forever),
              label: const Text('Delete My Account'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade300,
                side: BorderSide(color: Colors.red.shade300.withOpacity(0.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade400),
          const SizedBox(width: 16),
          Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, WidgetRef ref) {
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('DANGER: Delete Account'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                    'This action is irreversible and will permanently delete all your data. To confirm, please type "DELETE" below.'),
                const SizedBox(height: 20),
                TextField(
                  controller: confirmController,
                  decoration: const InputDecoration(
                      labelText: 'Type DELETE to confirm'),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel')),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade800),
                onPressed: () async {
                  if (confirmController.text == "DELETE") {
                    try {
                      Navigator.of(context).pop(); // Close dialog first
                      await ref.read(apiServiceProvider).deleteOwnAccount();
                      ref.read(authProvider.notifier).logout();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text(
                                'Account deleted successfully.')));
                        Navigator.of(context).popUntil((route) =>
                        route.isFirst);
                      }
                    } catch (e) {
                      if (context.mounted) ScaffoldMessenger
                          .of(context)
                          .showSnackBar(SnackBar(content: Text('Error: $e'),
                          backgroundColor: Colors.red));
                    }
                  }
                },
                child: const Text('Confirm Deletion'),
              ),
            ],
          ),
    );
  }
}