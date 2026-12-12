import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/class_slot.dart';
import '../providers/routine_provider.dart';
import '../utils/formatters.dart';

class RoutineFormScreen extends StatefulWidget {
  final ClassSlot? slot; // null = add new
  final String initialDay;

  const RoutineFormScreen({super.key, this.slot, this.initialDay = 'Sat'});

  @override
  State<RoutineFormScreen> createState() => _RoutineFormScreenState();
}

class _RoutineFormScreenState extends State<RoutineFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _course;
  late final TextEditingController _room;
  late String _day;
  late TimeOfDay _start;
  late TimeOfDay _end;

  bool get _isEdit => widget.slot != null;

  @override
  void initState() {
    super.initState();
    final s = widget.slot;
    _course = TextEditingController(text: s?.course ?? '');
    _room = TextEditingController(text: s?.room ?? '');
    _day = s?.day ?? widget.initialDay;
    _start = s == null ? const TimeOfDay(hour: 9, minute: 0) : fromHHmm(s.start);
    _end = s == null ? const TimeOfDay(hour: 10, minute: 30) : fromHHmm(s.end);
  }

  @override
  void dispose() {
    _course.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (minutesOf(_end) <= minutesOf(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }
    final provider = context.read<RoutineProvider>();
    final slot = ClassSlot(
      id: widget.slot?.id ?? newId(),
      day: _day,
      course: _course.text.trim(),
      start: toHHmm(_start),
      end: toHHmm(_end),
      room: _room.text.trim(),
    );
    if (_isEdit) {
      await provider.update(slot);
    } else {
      await provider.add(slot);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Class' : 'Add Class')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _course,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Course name'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Course name is required'
                    : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _day,
                decoration: const InputDecoration(labelText: 'Day'),
                items: RoutineProvider.days
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) => setState(() => _day = v ?? _day),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickTime(true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                            labelText: 'Start time',
                            suffixIcon: Icon(Icons.access_time)),
                        child: Text(formatTime(toHHmm(_start))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickTime(false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                            labelText: 'End time',
                            suffixIcon: Icon(Icons.access_time)),
                        child: Text(formatTime(toHHmm(_end))),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _room,
                decoration: const InputDecoration(labelText: 'Room (optional)'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_isEdit ? 'Save Changes' : 'Add Class'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
