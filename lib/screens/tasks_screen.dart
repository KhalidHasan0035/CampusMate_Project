import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/delete_background.dart';
import '../widgets/empty_state.dart';
import 'task_form_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _filter = 0; // 0 = all, 1 = pending, 2 = done

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final all = provider.sortedByDue;
    final List<Task> tasks = _filter == 0
        ? all
        : all.where((t) => _filter == 2 ? t.done : !t.done).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments & Tasks')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                _chip('All', 0),
                const SizedBox(width: 8),
                _chip('Pending', 1),
                const SizedBox(width: 8),
                _chip('Done', 2),
              ],
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? const EmptyState(
                    icon: Icons.checklist_outlined,
                    message: 'Nothing here.\nTap "Add Task" to create one.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    itemCount: tasks.length,
                    itemBuilder: (context, i) => _taskCard(context, tasks[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tasks-fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TaskFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _chip(String label, int value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  Widget _taskCard(BuildContext context, Task t) {
    final overdue = !t.done && daysUntil(t.dueDate) < 0;
    final info = '${t.courseCode.isEmpty ? '' : '${t.courseCode} • '}'
        '${formatDate(t.dueDate)}'
        '${t.done ? '' : ' • ${dueLabel(t.dueDate)}'}';

    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: const DeleteBackground(),
      confirmDismiss: (_) => confirmDelete(context, t.title),
      onDismissed: (_) => context.read<TaskProvider>().remove(t.id),
      child: Card(
        child: ListTile(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => TaskFormScreen(task: t)),
          ),
          leading: Checkbox(
            value: t.done,
            onChanged: (_) => context.read<TaskProvider>().toggle(t.id),
          ),
          title: Text(
            t.title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: t.done ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Text(
            info,
            style: TextStyle(color: overdue ? Colors.red : null),
          ),
        ),
      ),
    );
  }
}
