import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class UserVerificationScreen extends ConsumerWidget {
  const UserVerificationScreen({super.key});

  void _approveUser(BuildContext context, WidgetRef ref, String armyId) async {
    try {
      await ref.read(apiServiceProvider).verifyUser(armyId);
      ScaffoldMessenger.of(context).showSnackBar( const SnackBar(content: Text('User approved successfully!')), );
      ref.invalidate(pendingUsersProvider);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingUsersAsync = ref.watch(pendingUsersProvider);

    return Scaffold(
      body: pendingUsersAsync.when(
        data: (users) {
          if (users.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(pendingUsersProvider.future),
              child: ListView(children: const [Center(child: Text('No users awaiting verification.'))]),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(pendingUsersProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text('User ID: ${user.armyId}'),
                      Text('Email: ${user.email}'),
                      Text('Role: ${user.rank.toString().split('.').last}'),
                      const Divider(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: CustomButton(
                          text: 'Approve',
                          onPressed: () => _approveUser(context, ref, user.armyId),
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}