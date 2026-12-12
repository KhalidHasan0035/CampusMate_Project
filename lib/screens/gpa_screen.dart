import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_provider.dart';
import '../utils/gpa_calculator.dart';
import '../widgets/empty_state.dart';

class GpaScreen extends StatelessWidget {
  const GpaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final courses = provider.courses;
    final cs = Theme.of(context).colorScheme;

    final gpa = GpaCalculator.calculate(courses);
    final credits = GpaCalculator.gradedCredits(courses);

    return Scaffold(
      appBar: AppBar(
        title: const Text('GPA Calculator'),
        actions: [
          IconButton(
            tooltip: 'Clear all grades',
            icon: const Icon(Icons.restart_alt),
            onPressed: courses.isEmpty
                ? null
                : () => context.read<CourseProvider>().clearGrades(),
          ),
        ],
      ),
      body: courses.isEmpty
          ? const EmptyState(
              icon: Icons.calculate_outlined,
              message: 'Add your courses first,\nthen select grades here.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: cs.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text('Semester GPA',
                            style: TextStyle(color: cs.onPrimaryContainer)),
                        const SizedBox(height: 8),
                        Text(
                          gpa == null ? '--' : gpa.toStringAsFixed(2),
                          style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: cs.onPrimaryContainer),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Based on ${credits.toStringAsFixed(1)} graded credits',
                          style: TextStyle(color: cs.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Select grade for each course',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ...courses.map((c) {
                  final value =
                      GpaCalculator.gradePoints.containsKey(c.grade)
                          ? c.grade
                          : null;
                  return Card(
                    child: ListTile(
                      title: Text(c.name),
                      subtitle: Text('${c.code} • ${c.credit} credits'),
                      trailing: DropdownButton<String>(
                        value: value,
                        hint: const Text('Grade'),
                        underline: const SizedBox(),
                        items: GpaCalculator.grades
                            .map((g) => DropdownMenuItem(
                                value: g,
                                child: Text(
                                    '$g (${GpaCalculator.gradePoints[g]!.toStringAsFixed(2)})')))
                            .toList(),
                        onChanged: (g) =>
                            context.read<CourseProvider>().setGrade(c.id, g),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
