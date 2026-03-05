import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/medication.dart';
import '../providers/app_providers.dart';
import '../widgets/app_scaffold.dart';

class AddMedicationScreen extends ConsumerStatefulWidget {
  const AddMedicationScreen({super.key, this.initial});

  final Medication? initial;

  @override
  ConsumerState<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends ConsumerState<AddMedicationScreen> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  EyeSide _eye = EyeSide.both;
  ScheduleMode _mode = ScheduleMode.fixedTimes;
  int _frequency = 4;
  int _intervalHours = 4;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  final List<TimeOfDay> _fixedTimes = [
    const TimeOfDay(hour: 8, minute: 0),
    const TimeOfDay(hour: 12, minute: 0),
    const TimeOfDay(hour: 16, minute: 0),
    const TimeOfDay(hour: 21, minute: 0),
  ];

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _nameController.text = initial.name;
      _notesController.text = initial.notes ?? '';
      _eye = initial.eye;
      _mode = initial.scheduleMode;
      _frequency = initial.frequencyPerDay;
      _intervalHours = initial.intervalHours ?? 4;
      _startDate = initial.startDate;
      _endDate = initial.endDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return AppGradientScaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Medication' : 'Add Medication'),
        backgroundColor: Colors.transparent,
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<EyeSide>(
            value: _eye,
            decoration: const InputDecoration(labelText: 'Eye'),
            items: EyeSide.values
                .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                .toList(),
            onChanged: (value) => setState(() => _eye = value ?? EyeSide.both),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(labelText: 'Frequency/day'),
            keyboardType: TextInputType.number,
            controller: TextEditingController(text: _frequency.toString()),
            onChanged: (v) => _frequency = int.tryParse(v) ?? 4,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<ScheduleMode>(
            value: _mode,
            decoration: const InputDecoration(labelText: 'Schedule mode'),
            items: ScheduleMode.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                .toList(),
            onChanged: (value) => setState(() => _mode = value ?? _mode),
          ),
          const SizedBox(height: 8),
          if (_mode == ScheduleMode.fixedTimes) ...[
            Wrap(
              spacing: 8,
              children: _fixedTimes
                  .map((t) => Chip(label: Text(t.format(context))))
                  .toList(),
            ),
            TextButton(
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: const TimeOfDay(hour: 9, minute: 0),
                );
                if (picked == null) return;
                setState(() => _fixedTimes.add(picked));
              },
              child: const Text('Add fixed time'),
            ),
          ] else ...[
            TextField(
              decoration: const InputDecoration(labelText: 'Interval (hours)'),
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: _intervalHours.toString()),
              onChanged: (v) => _intervalHours = int.tryParse(v) ?? 4,
            ),
          ],
          const SizedBox(height: 8),
          ListTile(
            title: Text('Start date: ${_startDate.toIso8601String().split('T').first}'),
            trailing: const Icon(Icons.calendar_month),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDate: _startDate,
              );
              if (d != null) setState(() => _startDate = d);
            },
          ),
          ListTile(
            title: Text('End date: ${_endDate?.toIso8601String().split('T').first ?? 'Not set (7-day default)'}'),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: _startDate,
                lastDate: DateTime(2100),
                initialDate: _endDate ?? _startDate.add(const Duration(days: 6)),
              );
              if (d != null) setState(() => _endDate = d);
            },
          ),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              final medication = Medication(
                id: widget.initial?.id,
                name: _nameController.text.trim(),
                type: 'eye_drop',
                eye: _eye,
                frequencyPerDay: _frequency,
                scheduleMode: _mode,
                startDate: _startDate,
                endDate: _endDate,
                notes: _notesController.text.trim(),
                intervalHours: _mode == ScheduleMode.interval ? _intervalHours : null,
              );
              final fixedTimes = _fixedTimes
                  .map((t) => DateTime(0, 1, 1, t.hour, t.minute))
                  .toList();

              final controller = ref.read(appControllerProvider.notifier);
              if (editing) {
                await controller.updateMedication(medication, fixedTimes);
              } else {
                await controller.createMedication(medication, fixedTimes);
              }

              if (mounted) Navigator.pop(context);
            },
            child: Text(editing ? 'Update Medication' : 'Save Medication'),
          ),
        ],
      ),
    );
  }
}
