// lib/screens/add_edit_activity_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity.dart';
import '../providers/activities_provider.dart';

class AddEditActivityScreen extends StatefulWidget {
  final Activity? activity;
  const AddEditActivityScreen({super.key, this.activity});

  @override
  State<AddEditActivityScreen> createState() => _AddEditActivityScreenState();
}

class _AddEditActivityScreenState extends State<AddEditActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _typeCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _caloriesCtrl;
  late TextEditingController _notesCtrl;
  DateTime _pickedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final a = widget.activity;
    _typeCtrl = TextEditingController(text: a?.type ?? '');
    _durationCtrl = TextEditingController(text: a?.duration.toString() ?? '');
    _caloriesCtrl = TextEditingController(text: a?.calories.toString() ?? '');
    _notesCtrl = TextEditingController(text: a?.notes ?? '');
    _pickedDate = a?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _typeCtrl.dispose();
    _durationCtrl.dispose();
    _caloriesCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future _save() async {
    if (!_formKey.currentState!.validate()) return;
    final activity = Activity(
      id: widget.activity?.id,
      type: _typeCtrl.text.trim(),
      duration: int.tryParse(_durationCtrl.text.trim()) ?? 0,
      calories: int.tryParse(_caloriesCtrl.text.trim()) ?? 0,
      date: _pickedDate,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );
    final provider = Provider.of<ActivitiesProvider>(context, listen: false);
    if (widget.activity == null) {
      await provider.addActivity(activity);
    } else {
      await provider.updateActivity(activity);
    }
    if (mounted) Navigator.pop(context);
  }

  Future _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _pickedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_pickedDate));
    if (time == null) return;
    setState(() {
      _pickedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.activity != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Activity' : 'Add Activity')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _typeCtrl,
                decoration: const InputDecoration(labelText: 'Activity Type (e.g., Run, Gym)'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter activity type' : null,
              ),
              TextFormField(
                controller: _durationCtrl,
                decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter duration';
                  if (int.tryParse(v.trim()) == null) return 'Enter valid number';
                  return null;
                },
              ),
              TextFormField(
                controller: _caloriesCtrl,
                decoration: const InputDecoration(labelText: 'Calories burned (kcal)'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter calories';
                  if (int.tryParse(v.trim()) == null) return 'Enter valid number';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('Date: ${_pickedDate.toLocal().toString().split('.')[0]}')),
                  TextButton(onPressed: _pickDate, child: const Text('Change')),
                ],
              ),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Update Activity' : 'Add Activity'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
