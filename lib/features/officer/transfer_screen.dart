import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/user.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final _searchController = TextEditingController();
  UserInfo? _foundUser;
  bool _isLoading = false;
  String? _error;
  Bty? _selectedBty;

  void _searchUser() async {
    if (_searchController.text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
      _foundUser = null;
    });

    try {
      final user = await ref.read(apiServiceProvider).findUserByArmyId(_searchController.text.trim());
      setState(() {
        if (user != null) {
          _foundUser = user;
          _selectedBty = user.bty;
        } else {
          // --- THIS IS THE FIX ---
          // If the user is null, set a user-friendly error message.
          _error = 'No user found with User ID: ${_searchController.text}';
        }
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _confirmTransfer() async {
    if (_foundUser == null || _selectedBty == null) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).transferUserBty(_foundUser!.armyId, _selectedBty!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${_foundUser!.name} transferred successfully.'), backgroundColor: Colors.green)
        );
        // Reset the screen after successful transfer
        setState(() {
          _foundUser = null;
          _searchController.clear();
        });
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Personnel')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search by User ID',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                CustomButton(text: 'Search', onPressed: _isLoading ? null : _searchUser),
              ],
            ),
            const SizedBox(height: 24),

            // Results Area
            if (_isLoading)
              const Center(child: CircularProgressIndicator()),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            if (_foundUser != null)
              InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_foundUser!.name, style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text('Role: ${_foundUser!.rank.toString().split('.').last}'),
                    Text('Current Team: ${_foundUser!.bty.toString().split('.').last}'),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<Bty>(
                      value: _selectedBty,
                      decoration: const InputDecoration(labelText: 'Select New Team'),
                      items: Bty.values.where((b) => b != Bty.OC).map((bty) => DropdownMenuItem(value: bty, child: Text(bty.toString().split('.').last))).toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _selectedBty = value);
                      },
                    ),
                    const SizedBox(height: 24),
                    CustomButton(text: 'Confirm Transfer', onPressed: _confirmTransfer, isLoading: _isLoading),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}