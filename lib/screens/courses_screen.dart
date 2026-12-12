import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/delete_background.dart';
import '../widgets/empty_state.dart';
import 'course_form_screen.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final courses = provider.courses;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Courses')),
      body: courses.isEmpty
          ? const EmptyState(
              icon: Icons.menu_book_outlined,
              message: 'No courses yet.\nTap "Add Course" to get started.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: courses.length,
              itemBuilder: (context, i) {
                final c = courses[i];
                return Dismissible(
                  key: ValueKey(c.id),
                  direction: DismissDirection.endToStart,
                  background: const DeleteBackground(),
                  confirmDismiss: (_) => confirmDelete(context, c.name),
                  onDismissed: (_) =>
                      context.read<CourseProvider>().remove(c.id),
                  child: Card(
                    child: ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CourseFormScreen(course: c)),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: cs.primaryContainer,
                        child:
                            Icon(Icons.menu_book, color: cs.onPrimaryContainer),
                      ),
                      title: Text(c.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(c.teacher.isEmpty
                          ? c.code
                          : '${c.code} • ${c.teacher}'),
                      trailing: Text('${c.credit} cr'),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'courses-fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CourseFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Course'),
      ),
    );
  }
}
