import 'package:foundation/foundation.dart';

/// In-memory StorageService used by widget and provider tests.
final class TestStorage implements StorageService {
  final Map<String, List<Map<String, Object?>>> collections =
      <String, List<Map<String, Object?>>>{};
  final Map<String, Object?> settings = <String, Object?>{};

  @override
  Future<List<Map<String, Object?>>> readCollection(String name) async {
    return List<Map<String, Object?>>.from(collections[name] ?? const []);
  }

  @override
  Future<void> writeCollection(
    String name,
    List<Map<String, Object?>> rows,
  ) async {
    collections[name] = rows
        .map((row) => Map<String, Object?>.from(row))
        .toList(growable: false);
  }

  @override
  Future<Map<String, Object?>?> readSetting(String key) async {
    final value = settings[key];
    if (value is Map<Object?, Object?>) {
      return Map<String, Object?>.from(value);
    }
    return null;
  }

  @override
  Future<void> writeSetting(String key, Object? value) async {
    settings[key] = value;
  }
}
