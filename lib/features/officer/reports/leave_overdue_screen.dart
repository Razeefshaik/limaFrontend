import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/user.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class LeaveOverdueScreen extends ConsumerStatefulWidget {
  const LeaveOverdueScreen({super.key});

  @override
  ConsumerState<LeaveOverdueScreen> createState() => _LeaveOverdueScreenState();
}

class _LeaveOverdueScreenState extends ConsumerState<LeaveOverdueScreen> {
  final _daysController = TextEditingController(text: '180'); // Default to 6 months
  List<UserInfo>? _results;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  void _search() async {
    final days = int.tryParse(_daysController.text);
    if (days == null || days <= 0) {
      if (mounted) setState(() { _error = 'Please enter a valid number of days.'; _results = null; });
      return;
    }
    if (mounted) setState(() { _isLoading = true; _error = null; _results = null; });
    try {
      final results = await ref.read(apiServiceProvider).getUsersWithoutLeave(days);
      if (mounted) setState(() => _results = results);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leave Overdue Report')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _daysController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration( labelText: 'Show personnel without leave in last (days)', border: OutlineInputBorder(),),
                  ),
                ),
                const SizedBox(width: 16),
                CustomButton(text: 'Search', onPressed: _isLoading ? null : _search),
              ],
            ),
            const SizedBox(height: 16),
            if (_error != null) Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            if (_results != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Total Found: ${_results!.length}', style: Theme.of(context).textTheme.titleLarge),
              ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _results == null
                  ? const Center(child: Text('Press search to see results.'))
                  : _results!.isEmpty
                  ? const Center(child: Text('All subordinates have taken leave recently.'))
                  : ListView.builder(
                itemCount: _results!.length,
                itemBuilder: (context, index) {
                  final user = _results![index];
                  return InfoCard(
                    child: ListTile(
                      title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('User ID: ${user.armyId} | Role: ${user.rank.toString().split('.').last}'),
                      trailing: Text('Team: ${user.bty.toString().split('.').last}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}