import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/course_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/routine_provider.dart';
import '../providers/task_provider.dart';
import '../utils/formatters.dart';
import 'gpa_screen.dart';
import 'notices_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = context.watch<ProfileProvider>().profile;
    final courses = context.watch<CourseProvider>();
    final tasks = context.watch<TaskProvider>();
    final routine = context.watch<RoutineProvider>();

    final firstName = (profile?.name ?? 'Student').split(' ').first;
    final reminders = tasks.reminders;
    final todayClasses = routine.todaySlots;

    return Scaffold(
      appBar: AppBar(title: const Text('CampusMate')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Hello, $firstName 👋',
              style: textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Here is your academic overview', style: textTheme.bodyMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                    icon: Icons.menu_book,
                    value: '${courses.count}',
                    label: 'Courses',
                    color: Colors.indigo),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                    icon: Icons.pending_actions,
                    value: '${tasks.pendingCount}',
                    label: 'Pending Tasks',
                    color: Colors.orange),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionTitle('Quick Access'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.campaign,
                  label: 'Notices',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NoticesScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAction(
                  icon: Icons.calculate,
                  label: 'GPA Calculator',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GpaScreen()),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionTitle('🔔 Deadline Reminders'),
          const SizedBox(height: 8),
          if (reminders.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.check_circle, color: Colors.green),
                title: Text('No upcoming deadlines'),
                subtitle: Text('You are all caught up!'),
              ),
            )
          else
            ...reminders.take(5).map((t) => _ReminderTile(task: t)),
          const SizedBox(height: 20),
          _SectionTitle("Today's Classes"),
          const SizedBox(height: 8),
          if (todayClasses.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.weekend),
                title: Text('No classes today'),
              ),
            )
          else
            ...todayClasses.map(
              (s) => Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text(s.course,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      '${formatTime(s.start)} - ${formatTime(s.end)}'
                      '${s.room.isEmpty ? '' : ' • ${s.room}'}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w600));
  }
}

class _ReminderTile extends StatelessWidget {
  final Task task;
  const _ReminderTile({required this.task});

  @override
  Widget build(BuildContext context) {
    final d = daysUntil(task.dueDate);
    final Color color = d < 0
        ? Colors.red
        : (d <= 1 ? Colors.orange : Colors.green);

    return Card(
      child: ListTile(
        leading: Icon(d < 0 ? Icons.assignment_late : Icons.assignment,
            color: color),
        title: Text(task.title),
        subtitle: Text(
          '${task.courseCode.isEmpty ? '' : '${task.courseCode} • '}'
          '${dueLabel(task.dueDate)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(value,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, size: 30, color: cs.onPrimaryContainer),
              const SizedBox(height: 8),
              Text(label,
                  style: TextStyle(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
