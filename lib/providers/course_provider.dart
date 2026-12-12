import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../services/storage_service.dart';

class CourseProvider extends ChangeNotifier {
  static const _key = 'courses';
  final StorageService _storage;
  final List<Course> _courses = [];

  CourseProvider(this._storage) {
    for (final m in _storage.readList(_key)) {
      try {
        _courses.add(Course.fromJson(m));
      } catch (_) {}
    }
  }

  List<Course> get courses => List.unmodifiable(_courses);
  int get count => _courses.length;

  double get totalCredits => _courses.fold(0.0, (sum, c) => sum + c.credit);

  bool codeExists(String code, {String? ignoreId}) {
    final c = code.trim().toLowerCase();
    return _courses.any((x) => x.id != ignoreId && x.code.toLowerCase() == c);
  }

  Future<void> add(Course c) async {
    _courses.add(c);
    await _save();
  }

  Future<void> update(Course updated) async {
    final i = _courses.indexWhere((c) => c.id == updated.id);
    if (i == -1) return;
    _courses[i] = updated;
    await _save();
  }

  Future<void> remove(String id) async {
    _courses.removeWhere((c) => c.id == id);
    await _save();
  }

  Future<void> setGrade(String id, String? grade) async {
    final i = _courses.indexWhere((c) => c.id == id);
    if (i == -1) return;
    _courses[i] = grade == null
        ? _courses[i].copyWith(clearGrade: true)
        : _courses[i].copyWith(grade: grade);
    await _save();
  }

  Future<void> clearGrades() async {
    for (var i = 0; i < _courses.length; i++) {
      _courses[i] = _courses[i].copyWith(clearGrade: true);
    }
    await _save();
  }

  Future<void> _save() async {
    notifyListeners();
    await _storage.writeList(_key, _courses.map((c) => c.toJson()).toList());
  }
}
