import 'package:flutter/foundation.dart';

import '../models/notice.dart';
import '../services/storage_service.dart';

class NoticeProvider extends ChangeNotifier {
  static const _key = 'notices';
  final StorageService _storage;
  final List<Notice> _notices = [];

  NoticeProvider(this._storage) {
    if (_storage.has(_key)) {
      for (final m in _storage.readList(_key)) {
        try {
          _notices.add(Notice.fromJson(m));
        } catch (_) {}
      }
    } else {
      // First launch: add a few sample notices.
      _notices.addAll(_seed());
      _storage.writeList(_key, _notices.map((n) => n.toJson()).toList());
    }
  }

  static List<Notice> _seed() {
    final now = DateTime.now();
    return [
      Notice(
        id: 'seed1',
        title: 'Welcome to CampusMate',
        body: 'Add your courses, assignments and class routine to get started. '
            'You can also post your own notices here.',
        date: now,
      ),
      Notice(
        id: 'seed2',
        title: 'Mid-term exam schedule',
        body: 'Mid-term exams will start from the first week of November. '
            'Please check the department notice board for the detailed routine.',
        date: now.subtract(const Duration(days: 2)),
      ),
      Notice(
        id: 'seed3',
        title: 'Library timing update',
        body: 'The central library will remain open until 8:00 PM during exam weeks.',
        date: now.subtract(const Duration(days: 5)),
      ),
    ];
  }

  List<Notice> get sortedNotices {
    final l = [..._notices];
    l.sort((a, b) => b.date.compareTo(a.date));
    return l;
  }

  Future<void> add(Notice n) async {
    _notices.add(n);
    await _save();
  }

  Future<void> remove(String id) async {
    _notices.removeWhere((n) => n.id == id);
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    await _storage.writeList(_key, _notices.map((n) => n.toJson()).toList());
  }
}
