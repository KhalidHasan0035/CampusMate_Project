import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/course_provider.dart';
import '../providers/task_provider.dart';
import '../utils/formatters.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task; // null = add new

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late DateTime _due;
  String? _courseCode;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = TextEditingController(text: t?.title ?? '');
    _due = t?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    _courseCode = (t == null || t.courseCode.isEmpty) ? null : t.courseCode;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _due = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TaskProvider>();

    if (_isEdit) {
      await provider.update(widget.task!.copyWith(
        title: _title.text.trim(),
        courseCode: _courseCode ?? '',
        dueDate: _due,
      ));
    } else {
      await provider.add(Task(
        id: newId(),
        title: _title.text.trim(),
        courseCode: _courseCode ?? '',
        dueDate: _due,
      ));
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final codes =
        context.read<CourseProvider>().courses.map((c) => c.code).toList();
    final current = codes.contains(_courseCode) ? _courseCode : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Task' : 'Add Task')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Task title'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Task title is required'
                    : null,
              ),
              const SizedBox(height: 14),
              if (codes.isEmpty)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tip: add a course first to link this task to it (optional).',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  value: current,
                  decoration:
                      const InputDecoration(labelText: 'Course (optional)'),
                  items: codes
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _courseCode = v),
                ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Due date',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(formatDate(_due)),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_isEdit ? 'Save Changes' : 'Add Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
