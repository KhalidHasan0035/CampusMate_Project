import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/storage_service.dart';
import '../utils/formatters.dart';

class TaskProvider extends ChangeNotifier {
  static const _key = 'tasks';
  static const int reminderWindowDays = 3;

  final StorageService _storage;
  final List<Task> _tasks = [];

  TaskProvider(this._storage) {
    for (final m in _storage.readList(_key)) {
      try {
        _tasks.add(Task.fromJson(m));
      } catch (_) {}
    }
  }

  List<Task> get sortedByDue {
    final l = [..._tasks];
    l.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return l;
  }

  int get pendingCount => _tasks.where((t) => !t.done).length;

  /// Pending tasks that are overdue or due within the next few days.
  List<Task> get reminders {
    final l = _tasks
        .where((t) => !t.done && daysUntil(t.dueDate) <= reminderWindowDays)
        .toList();
    l.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return l;
  }

  Future<void> add(Task t) async {
    _tasks.add(t);
    await _save();
  }

  Future<void> update(Task updated) async {
    final i = _tasks.indexWhere((t) => t.id == updated.id);
    if (i == -1) return;
    _tasks[i] = updated;
    await _save();
  }

  Future<void> toggle(String id) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i] = _tasks[i].copyWith(done: !_tasks[i].done);
    await _save();
  }

  Future<void> remove(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    await _storage.writeList(_key, _tasks.map((t) => t.toJson()).toList());
  }
}
