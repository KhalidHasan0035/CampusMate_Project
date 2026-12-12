import 'package:flutter/foundation.dart';

import '../models/class_slot.dart';
import '../services/storage_service.dart';

class RoutineProvider extends ChangeNotifier {
  static const _key = 'routine';
  static const List<String> days = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'];

  final StorageService _storage;
  final List<ClassSlot> _slots = [];

  RoutineProvider(this._storage) {
    for (final m in _storage.readList(_key)) {
      try {
        _slots.add(ClassSlot.fromJson(m));
      } catch (_) {}
    }
  }

  List<ClassSlot> slotsFor(String day) {
    final l = _slots.where((s) => s.day == day).toList();
    l.sort((a, b) => a.start.compareTo(b.start));
    return l;
  }

  /// DateTime.weekday: 1 = Monday ... 7 = Sunday.
  static String dayName(DateTime d) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[d.weekday - 1];
  }

  List<ClassSlot> get todaySlots => slotsFor(dayName(DateTime.now()));

  Future<void> add(ClassSlot s) async {
    _slots.add(s);
    await _save();
  }

  Future<void> update(ClassSlot updated) async {
    final i = _slots.indexWhere((s) => s.id == updated.id);
    if (i == -1) return;
    _slots[i] = updated;
    await _save();
  }

  Future<void> remove(String id) async {
    _slots.removeWhere((s) => s.id == id);
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    await _storage.writeList(_key, _slots.map((s) => s.toJson()).toList());
  }
}
