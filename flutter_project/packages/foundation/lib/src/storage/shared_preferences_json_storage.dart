import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'storage_service.dart';

/// Default zero-dependency storage: JSON documents inside SharedPreferences.
final class SharedPreferencesJsonStorage implements StorageService {
  SharedPreferencesJsonStorage(this._preferences);

  static const String _collectionPrefix = 'foundation.collection.';
  static const String _settingPrefix = 'foundation.setting.';

  final SharedPreferences _preferences;

  /// Async factory because platform preferences need initialization.
  static Future<SharedPreferencesJsonStorage> create() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesJsonStorage(preferences);
  }

  @override
  Future<List<Map<String, Object?>>> readCollection(String name) async {
    final raw = _preferences.getString('$_collectionPrefix$name');
    if (raw == null || raw.isEmpty) {
      return const <Map<String, Object?>>[];
    }
    final List<Object?> decoded;
    try {
      final value = jsonDecode(raw);
      if (value is! List<Object?>) {
        return const <Map<String, Object?>>[];
      }
      decoded = value;
    } on Object {
      // Corrupt local data degrades to an empty collection, never a crash.
      return const <Map<String, Object?>>[];
    }
    return decoded
        .whereType<Map<Object?, Object?>>()
        .map((row) => Map<String, Object?>.from(row))
        .toList(growable: false);
  }

  @override
  Future<void> writeCollection(
    String name,
    List<Map<String, Object?>> rows,
  ) async {
    await _preferences.setString(
      '$_collectionPrefix$name',
      jsonEncode(rows),
    );
  }

  @override
  Future<Map<String, Object?>?> readSetting(String key) async {
    final raw = _preferences.getString('$_settingPrefix$key');
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<Object?, Object?>) {
        return Map<String, Object?>.from(decoded);
      }
    } on Object {
      // Corrupt local setting degrades to absence, never a crash.
    }
    return null;
  }

  @override
  Future<void> writeSetting(String key, Object? value) async {
    await _preferences.setString('$_settingPrefix$key', jsonEncode(value));
  }
}
