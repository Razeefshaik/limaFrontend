import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/shared_widgets/custom_button.dart';

class AddLegacyLeaveScreen extends ConsumerStatefulWidget {
  const AddLegacyLeaveScreen({super.key});

  @override
  ConsumerState<AddLegacyLeaveScreen> createState() => _AddLegacyLeaveScreenState();
}

class _AddLegacyLeaveScreenState extends ConsumerState<AddLegacyLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _armyIdController = TextEditingController();
  final _reasonController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _armyIdController.dispose();
    _reasonController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      // Allow picking past dates for legacy leaves
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isFromDate) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
      });
    }
  }

  void _submitLegacyLeave() async {
    if (_formKey.currentState?.validate() != true) return;

    if (_fromDate == null || _toDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select both dates.')));
      return;
    }
    if (_toDate!.isBefore(_fromDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('"To Date" cannot be before "From Date".')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).addLegacyLeave(
        armyId: _armyIdController.text,
        fromDate: _fromDate!,
        toDate: _toDate!,
        reason: _reasonController.text,
        location: _locationController.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Legacy leave added successfully.'), backgroundColor: Colors.green));
        Navigator.of(context).pop();
      }
    } catch(e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Legacy Leave Record')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(controller: _armyIdController, decoration: const InputDecoration(labelText: "User ID"), validator: (val) => val!.isEmpty ? 'Required' : null),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, true),
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'From Date', prefixIcon: Icon(Icons.calendar_today)),
                      child: Text(_fromDate?.toLocal().toString().split(' ')[0] ?? 'Select Date'),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(context, false),
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'To Date', prefixIcon: Icon(Icons.calendar_today)),
                      child: Text(_toDate?.toLocal().toString().split(' ')[0] ?? 'Select Date'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(controller: _reasonController, decoration: const InputDecoration(labelText: 'Reason for Leave'), maxLines: 3, validator: (val) => val!.isEmpty ? 'Required' : null),
            const SizedBox(height: 24),
            TextFormField(controller: _locationController, decoration: const InputDecoration(labelText: 'Leave AL/CL'), validator: (val) => val!.isEmpty ? 'Required' : null),
            const SizedBox(height: 32),
            CustomButton(text: 'Submit Record', onPressed: _isLoading ? null : _submitLegacyLeave, isLoading: _isLoading),
          ],
        ),
      ),
    );
  }
}