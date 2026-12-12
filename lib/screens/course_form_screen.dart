import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_provider.dart';
import '../utils/formatters.dart';

class CourseFormScreen extends StatefulWidget {
  final Course? course; // null = add new

  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _credit;
  late final TextEditingController _teacher;

  bool get _isEdit => widget.course != null;

  @override
  void initState() {
    super.initState();
    final c = widget.course;
    _code = TextEditingController(text: c?.code ?? '');
    _name = TextEditingController(text: c?.name ?? '');
    _credit = TextEditingController(text: c == null ? '3' : '${c.credit}');
    _teacher = TextEditingController(text: c?.teacher ?? '');
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _credit.dispose();
    _teacher.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<CourseProvider>();

    if (_isEdit) {
      await provider.update(widget.course!.copyWith(
        code: _code.text.trim(),
        name: _name.text.trim(),
        credit: double.parse(_credit.text.trim()),
        teacher: _teacher.text.trim(),
      ));
    } else {
      await provider.add(Course(
        id: newId(),
        code: _code.text.trim(),
        name: _name.text.trim(),
        credit: double.parse(_credit.text.trim()),
        teacher: _teacher.text.trim(),
      ));
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Course' : 'Add Course')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                    labelText: 'Course code (e.g. CSE 305)'),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return 'Course code is required';
                  if (context
                      .read<CourseProvider>()
                      .codeExists(s, ignoreId: widget.course?.id)) {
                    return 'This course code already exists';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Course name'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Course name is required'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _credit,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Credit hours'),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  if (n == null) return 'Enter a valid number';
                  if (n < 0.5 || n > 6) {
                    return 'Credit must be between 0.5 and 6';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _teacher,
                textCapitalization: TextCapitalization.words,
                decoration:
                    const InputDecoration(labelText: 'Teacher (optional)'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_isEdit ? 'Save Changes' : 'Add Course'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
