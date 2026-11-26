import '../domain/memory.dart';

/// C3 memory port: write, recall, correction and snapshot exchange.
abstract interface class MemoryPort {
  Future<void> remember(MemoryDraft draft);

  Future<List<MemoryItem>> recall(RecallQuery query);

  Future<void> markOutdated(String memoryId);

  Future<void> selfCorrect(String memoryId, String correctedContent);

  /// Returns a JSON document; writing it to a file is a derived-app concern.
  Future<String> exportSnapshot({String? spaceId});

  Future<void> importSnapshot(String jsonDocument);
}
