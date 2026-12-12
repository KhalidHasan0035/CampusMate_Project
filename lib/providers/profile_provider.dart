import 'package:flutter/foundation.dart';

import '../models/student_profile.dart';
import '../services/storage_service.dart';

class ProfileProvider extends ChangeNotifier {
  static const _key = 'profile';
  final StorageService _storage;
  StudentProfile? _profile;

  ProfileProvider(this._storage) {
    final m = _storage.readMap(_key);
    if (m != null) {
      try {
        _profile = StudentProfile.fromJson(m);
      } catch (_) {
        _profile = null;
      }
    }
  }

  StudentProfile? get profile => _profile;
  bool get isSetup => _profile != null;

  Future<void> save(StudentProfile p) async {
    _profile = p;
    notifyListeners();
    await _storage.writeMap(_key, p.toJson());
  }
}
