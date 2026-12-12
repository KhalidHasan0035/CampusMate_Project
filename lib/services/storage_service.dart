import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small wrapper around SharedPreferences that stores lists/maps as JSON.
class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  bool has(String key) => _prefs.containsKey(key);

  List<Map<String, dynamic>> readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> list) async {
    await _prefs.setString(key, jsonEncode(list));
  }

  Map<String, dynamic>? readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeMap(String key, Map<String, dynamic> map) async {
    await _prefs.setString(key, jsonEncode(map));
  }
}
