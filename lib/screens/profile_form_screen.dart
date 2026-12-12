import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/student_profile.dart';
import '../providers/profile_provider.dart';

/// Used for first-time setup ([isSetup] = true) and for editing the profile.
class ProfileFormScreen extends StatefulWidget {
  final bool isSetup;

  const ProfileFormScreen({super.key, this.isSetup = false});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _id;
  late final TextEditingController _dept;
  late final TextEditingController _semester;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileProvider>().profile;
    _name = TextEditingController(text: p?.name ?? '');
    _id = TextEditingController(text: p?.studentId ?? '');
    _dept = TextEditingController(text: p?.department ?? '');
    _semester = TextEditingController(text: p?.semester ?? '');
    _email = TextEditingController(text: p?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _dept.dispose();
    _semester.dispose();
    _email.dispose();
    super.dispose();
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = StudentProfile(
      name: _name.text.trim(),
      studentId: _id.text.trim(),
      department: _dept.text.trim(),
      semester: _semester.text.trim(),
      email: _email.text.trim(),
    );
    await context.read<ProfileProvider>().save(profile);
    if (!mounted) return;
    if (!widget.isSetup) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSetup ? 'Welcome to CampusMate' : 'Edit Profile'),
        automaticallyImplyLeading: !widget.isSetup,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (widget.isSetup) ...[
                CircleAvatar(
                  radius: 40,
                  backgroundColor: cs.primaryContainer,
                  child: Icon(Icons.school,
                      size: 44, color: cs.onPrimaryContainer),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tell us a bit about yourself to get started.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
              ],
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                    labelText: 'Full name', prefixIcon: Icon(Icons.person)),
                validator: (v) => _required(v, 'Name'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _id,
                decoration: const InputDecoration(
                    labelText: 'Student ID', prefixIcon: Icon(Icons.badge)),
                validator: (v) => _required(v, 'Student ID'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dept,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                    labelText: 'Department', prefixIcon: Icon(Icons.school)),
                validator: (v) => _required(v, 'Department'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _semester,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Current semester (1-12)',
                    prefixIcon: Icon(Icons.timeline)),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null) return 'Enter a number';
                  if (n < 1 || n > 12) return 'Semester must be 1 to 12';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                    labelText: 'Email', prefixIcon: Icon(Icons.email)),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return 'Email is required';
                  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
                  return ok ? null : 'Enter a valid email address';
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(widget.isSetup ? 'Get Started' : 'Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
