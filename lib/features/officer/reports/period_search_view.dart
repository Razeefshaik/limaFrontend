import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lima/core/models/leave_request.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';
import 'package:lima/core/shared_widgets/info_card.dart';

class PeriodSearchView extends ConsumerStatefulWidget {
  const PeriodSearchView({super.key});

  @override
  ConsumerState<PeriodSearchView> createState() => _PeriodSearchViewState();
}

class _PeriodSearchViewState extends ConsumerState<PeriodSearchView> {
  final _daysController = TextEditingController(text: '30');
  List<LeaveRequest>? _results;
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
      final results = await ref.read(apiServiceProvider).getLeavesInLastDays(days);
      if (mounted) setState(() => _results = results);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Search Leaves by Period')),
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
                    decoration: const InputDecoration( labelText: 'Show Leaves in the Last (days)', border: OutlineInputBorder(),),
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
                  ? const Center(child: Text('No approved leaves found in this period.'))
                  : ListView.builder(
                itemCount: _results!.length,
                itemBuilder: (context, index) {
                  final leave = _results![index];
                  return InfoCard(
                    child: ListTile(
                      title: Text(leave.user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('User ID: ${leave.user.armyId} | Team: ${leave.user.bty.toString().split('.').last}'),
                      trailing: Text('${formatter.format(leave.fromDate)}\nto\n${formatter.format(leave.toDate)}', textAlign: TextAlign.right),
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