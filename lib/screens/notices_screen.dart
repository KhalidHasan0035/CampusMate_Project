import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/notice.dart';
import '../providers/notice_provider.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/delete_background.dart';
import '../widgets/empty_state.dart';
import 'notice_form_screen.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  void _showNotice(BuildContext context, Notice n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n.title,
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(formatDate(n.date),
                style: TextStyle(color: Theme.of(ctx).colorScheme.outline)),
            const SizedBox(height: 16),
            Text(n.body),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watch<NoticeProvider>().sortedNotices;

    return Scaffold(
      appBar: AppBar(title: const Text('University Notices')),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.campaign_outlined,
              message: 'No notices yet.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: notices.length,
              itemBuilder: (context, i) {
                final n = notices[i];
                return Dismissible(
                  key: ValueKey(n.id),
                  direction: DismissDirection.endToStart,
                  background: const DeleteBackground(),
                  confirmDismiss: (_) => confirmDelete(context, n.title),
                  onDismissed: (_) =>
                      context.read<NoticeProvider>().remove(n.id),
                  child: Card(
                    child: ListTile(
                      onTap: () => _showNotice(context, n),
                      leading: const Icon(Icons.campaign),
                      title: Text(n.title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(formatDate(n.date)),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'notices-fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NoticeFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Notice'),
      ),
    );
  }
}
