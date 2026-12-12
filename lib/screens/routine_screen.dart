import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/routine_provider.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/delete_background.dart';
import '../widgets/empty_state.dart';
import 'routine_form_screen.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoutineProvider>();
    const days = RoutineProvider.days;
    final todayIndex = days.indexOf(RoutineProvider.dayName(DateTime.now()));

    return DefaultTabController(
      length: days.length,
      initialIndex: todayIndex < 0 ? 0 : todayIndex,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Class Routine'),
          bottom: TabBar(tabs: days.map((d) => Tab(text: d)).toList()),
        ),
        body: TabBarView(
          children: days.map((d) {
            final slots = provider.slotsFor(d);
            if (slots.isEmpty) {
              return const EmptyState(
                icon: Icons.event_available,
                message: 'No classes on this day.',
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: slots.length,
              itemBuilder: (context, i) {
                final s = slots[i];
                return Dismissible(
                  key: ValueKey(s.id),
                  direction: DismissDirection.endToStart,
                  background: const DeleteBackground(),
                  confirmDismiss: (_) => confirmDelete(context, s.course),
                  onDismissed: (_) =>
                      context.read<RoutineProvider>().remove(s.id),
                  child: Card(
                    child: ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => RoutineFormScreen(slot: s)),
                      ),
                      leading: const Icon(Icons.access_time),
                      title: Text(s.course,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          '${formatTime(s.start)} - ${formatTime(s.end)}'
                          '${s.room.isEmpty ? '' : ' • ${s.room}'}'),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
        floatingActionButton: Builder(
          builder: (ctx) => FloatingActionButton.extended(
            heroTag: 'routine-fab',
            onPressed: () {
              final i = DefaultTabController.of(ctx).index;
              Navigator.push(
                ctx,
                MaterialPageRoute(
                  builder: (_) => RoutineFormScreen(initialDay: days[i]),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Class'),
          ),
        ),
      ),
    );
  }
}
