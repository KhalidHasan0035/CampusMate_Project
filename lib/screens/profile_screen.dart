import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/task_provider.dart';
import 'profile_form_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final profile = context.watch<ProfileProvider>().profile;
    final courses = context.watch<CourseProvider>();
    final tasks = context.watch<TaskProvider>();

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: cs.primaryContainer,
              child: Text(
                profile.name.isEmpty ? '?' : profile.name[0].toUpperCase(),
                style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: cs.onPrimaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(profile.name,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          Center(child: Text(profile.email)),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.badge),
              title: const Text('Student ID'),
              subtitle: Text(profile.studentId),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.school),
              title: const Text('Department'),
              subtitle: Text(profile.department),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.timeline),
              title: const Text('Semester'),
              subtitle: Text('Semester ${profile.semester}'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.insights),
              title: const Text('Summary'),
              subtitle: Text(
                '${courses.count} courses • '
                '${courses.totalCredits.toStringAsFixed(1)} credits • '
                '${tasks.pendingCount} pending tasks',
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileFormScreen()),
            ),
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
          ),
        ],
      ),
    );
  }
}
