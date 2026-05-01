import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/models/health_report.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';

class HealthReportFormScreen extends ConsumerStatefulWidget {
  const HealthReportFormScreen({super.key});

  @override
  ConsumerState<HealthReportFormScreen> createState() =>
      _HealthReportFormScreenState();
}

class _HealthReportFormScreenState
    extends ConsumerState<HealthReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptomsController = TextEditingController();
  HealthStatus _selectedStatus = HealthStatus.FIT;
  bool _isLoading = false;

  @override
  void dispose() {
    _symptomsController.dispose();
    super.dispose();
  }

  void _submitReport() async {
    if (_formKey.currentState?.validate() != true) return;

    setState(() { _isLoading = true; });

    try {
      await ref.read(apiServiceProvider).submitHealthReport(
        status: _selectedStatus,
        symptoms: _symptomsController.text.isNotEmpty
            ? _symptomsController.text
            : null,
      );

      if (mounted) {
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Success'),
            content: const Text('Your health report has been submitted.'),
            actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
          ),
        );
        if(mounted) Navigator.of(context).pop();
      }

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if(mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Health Report')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<HealthStatus>(
                value: _selectedStatus,
                decoration: const InputDecoration(labelText: 'Current Health Status'),
                items: HealthStatus.values
                    .map((status) => DropdownMenuItem(
                  value: status,
                  child: Text(status.toString().split('.').last.replaceAll('_', ' ')),
                ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
              const SizedBox(height: 24),
              if (_selectedStatus != HealthStatus.FIT)
                TextFormField(
                  controller: _symptomsController,
                  decoration: const InputDecoration(
                      labelText: 'Symptoms / Remarks (Optional)'),
                  maxLines: 4,
                ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Submit Report',
                onPressed: _isLoading ? null : _submitReport,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}