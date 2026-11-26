import 'dart:convert';

import '../../domain/character.dart';
import '../../domain/habit_profile.dart';
import '../../domain/memory.dart';
import '../../ports/memory_port.dart';
import '../../ports/profile_ports.dart';
import '../../storage/storage_service.dart';
import 'local_defaults.dart';
import 'local_json.dart';

/// C4 character cards backed by the JSON storage collection.
final class LocalCharacterPort implements CharacterPort {
  LocalCharacterPort(this._storage);

  final StorageService _storage;

  @override
  Future<CharacterCard> upsert(CharacterCard card) async {
    final rows = await _storage.readCollection(COLLECTION_CHARACTERS);
    final updated = <Map<String, Object?>>[
      ...rows.where((row) => row['id'] != card.id),
      card.toJson(),
    ];
    await _storage.writeCollection(COLLECTION_CHARACTERS, updated);
    return card;
  }

  @override
  Future<CharacterCard?> getById(String id) async {
    final rows = await _storage.readCollection(COLLECTION_CHARACTERS);
    for (final row in rows) {
      if (row['id'] == id) {
        return CharacterCard.fromJson(row);
      }
    }
    return null;
  }

  @override
  Future<List<CharacterCard>> listAll() async {
    final rows = await _storage.readCollection(COLLECTION_CHARACTERS);
    return rows.map(CharacterCard.fromJson).toList(growable: false);
  }

  @override
  Future<void> delete(String id) async {
    final rows = await _storage.readCollection(COLLECTION_CHARACTERS);
    await _storage.writeCollection(
      COLLECTION_CHARACTERS,
      rows.where((row) => row['id'] != id).toList(growable: false),
    );
  }
}

/// C6 habits backed by the JSON storage collection.
final class LocalHabitPort implements HabitPort {
  LocalHabitPort(this._storage);

  final StorageService _storage;

  @override
  Future<HabitProfile> resolve(String characterId) async {
    final rows = await _storage.readCollection(COLLECTION_HABITS);
    for (final row in rows) {
      if (row['characterId'] == characterId) {
        return HabitProfile.fromJson(row);
      }
    }
    return HabitProfile.empty(characterId);
  }

  @override
  Future<void> save(HabitProfile profile) async {
    final rows = await _storage.readCollection(COLLECTION_HABITS);
    final updated = <Map<String, Object?>>[
      ...rows.where(
        (row) =>
            row['id'] != profile.id && row['characterId'] != profile.characterId,
      ),
      profile.toJson(),
    ];
    await _storage.writeCollection(COLLECTION_HABITS, updated);
  }
}

/// C3 memory backed by the JSON storage collection.
final class LocalMemoryPort implements MemoryPort {
  LocalMemoryPort(this._storage);

  final StorageService _storage;

  @override
  Future<void> remember(MemoryDraft draft) async {
    final now = DateTime.now();
    final item = MemoryItem(
      id: newId('memory'),
      characterId: draft.characterId,
      spaceId: draft.spaceId,
      category: draft.category,
      content: draft.content,
      sourceSessionId: draft.sourceSessionId,
      createdAt: now,
      updatedAt: now,
    );
    final rows = await _storage.readCollection(COLLECTION_MEMORIES);
    await _storage.writeCollection(
      COLLECTION_MEMORIES,
      <Map<String, Object?>>[...rows, item.toJson()],
    );
  }

  @override
  Future<List<MemoryItem>> recall(RecallQuery query) async {
    final rows = await _storage.readCollection(COLLECTION_MEMORIES);
    final items = rows.map(MemoryItem.fromJson).where((item) {
      if (item.characterId != query.characterId) {
        return false;
      }
      if (query.spaceId != null && item.spaceId != query.spaceId) {
        return false;
      }
      final categories = query.categories;
      if (categories != null &&
          categories.isNotEmpty &&
          !categories.contains(item.category)) {
        return false;
      }
      return true;
    }).toList();
    items.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items.take(query.limit).toList(growable: false);
  }

  @override
  Future<void> markOutdated(String memoryId) async =>
      _update(memoryId, (row) => <String, Object?>{
            ...row,
            'status': MemoryStatus.outdated.wireValue,
            'updatedAt': DateTime.now().toIso8601String(),
          });

  @override
  Future<void> selfCorrect(String memoryId, String correctedContent) async =>
      _update(memoryId, (row) => <String, Object?>{
            ...row,
            'content': correctedContent,
            'status': MemoryStatus.corrected.wireValue,
            'updatedAt': DateTime.now().toIso8601String(),
          });

  @override
  Future<String> exportSnapshot({String? spaceId}) async {
    var rows = await _storage.readCollection(COLLECTION_MEMORIES);
    if (spaceId != null) {
      rows = rows.where((row) => row['spaceId'] == spaceId).toList();
    }
    return jsonEncode(<String, Object?>{
      'schemaVersion': 1,
      'memories': rows,
    });
  }

  @override
  Future<void> importSnapshot(String jsonDocument) async {
    final decoded = jsonDecode(jsonDocument);
    final List<Map<String, Object?>> incoming;
    if (decoded is Map<Object?, Object?>) {
      incoming = readRows(decoded['memories']);
    } else if (decoded is List<Object?>) {
      incoming = readRows(decoded);
    } else {
      throw const FormatException('Unsupported memory snapshot shape.');
    }
    final existing = await _storage.readCollection(COLLECTION_MEMORIES);
    final knownIds = incoming.map((row) => row['id']).toSet();
    final merged = <Map<String, Object?>>[
      ...existing.where((row) => !knownIds.contains(row['id'])),
      ...incoming,
    ];
    await _storage.writeCollection(COLLECTION_MEMORIES, merged);
  }

  Future<void> _update(
    String memoryId,
    Map<String, Object?> Function(Map<String, Object?> row) mutate,
  ) async {
    final rows = await _storage.readCollection(COLLECTION_MEMORIES);
    var changed = false;
    final updated = rows.map((row) {
      if (row['id'] != memoryId) {
        return row;
      }
      changed = true;
      return mutate(row);
    }).toList(growable: false);
    if (changed) {
      await _storage.writeCollection(COLLECTION_MEMORIES, updated);
    }
  }
}
