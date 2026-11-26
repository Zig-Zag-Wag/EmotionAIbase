/// Storage boundary. Derived apps may replace this with drift or another engine.
abstract interface class StorageService {
  Future<List<Map<String, Object?>>> readCollection(String name);

  Future<void> writeCollection(String name, List<Map<String, Object?>> rows);

  Future<Map<String, Object?>?> readSetting(String key);

  Future<void> writeSetting(String key, Object? value);
}
