import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import 'adapter_state.dart';
import 'infrastructure_providers.dart';
import 'repository_providers.dart';
import 'selection_providers.dart';

/// L3: character list with loading/error states.
final AsyncNotifierProvider<CharacterListNotifier, List<CharacterCard>>
    characterListProvider =
    AsyncNotifierProvider<CharacterListNotifier, List<CharacterCard>>(
  CharacterListNotifier.new,
);

class CharacterListNotifier extends AsyncNotifier<List<CharacterCard>> {
  @override
  Future<List<CharacterCard>> build() async {
    final repository = await ref.watch(characterRepositoryProvider.future);
    return repository.listAll();
  }

  /// Returns null on success, otherwise an error description for the UI.
  Future<String?> add(CharacterCard card) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final repository = await ref.read(characterRepositoryProvider.future);
      await repository.upsert(card);
      return repository.listAll();
    });
    state = result;
    return result.hasError ? 'save_failed' : null;
  }

  Future<void> remove(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = await ref.read(characterRepositoryProvider.future);
      await repository.delete(id);
      return repository.listAll();
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = await ref.read(characterRepositoryProvider.future);
      return repository.listAll();
    });
  }
}

/// L3: memories for the selected character; empty is a normal state.
final AsyncNotifierProvider<MemoryNotifier, List<MemoryItem>> memoryProvider =
    AsyncNotifierProvider<MemoryNotifier, List<MemoryItem>>(
  MemoryNotifier.new,
);

class MemoryNotifier extends AsyncNotifier<List<MemoryItem>> {
  @override
  Future<List<MemoryItem>> build() async {
    final characterId = ref.watch(activeCharacterIdProvider);
    if (characterId == null || characterId.isEmpty) {
      return const <MemoryItem>[];
    }
    final repository = await ref.watch(memoryRepositoryProvider.future);
    return repository.recall(RecallQuery(characterId: characterId));
  }

  Future<void> markOutdated(String memoryId) async {
    await _mutate((repository) => repository.markOutdated(memoryId));
  }

  Future<void> selfCorrect(String memoryId, String correctedContent) async {
    await _mutate(
      (repository) => repository.selfCorrect(memoryId, correctedContent),
    );
  }

  Future<String> exportSnapshot({String? spaceId}) async {
    final repository = await ref.read(memoryRepositoryProvider.future);
    return repository.exportSnapshot(spaceId: spaceId);
  }

  Future<void> importSnapshot(String jsonDocument) async {
    await _mutate((repository) => repository.importSnapshot(jsonDocument));
  }

  Future<void> _mutate(Future<void> Function(MemoryPort repository) action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = await ref.read(memoryRepositoryProvider.future);
      await action(repository);
      final characterId = ref.read(activeCharacterIdProvider);
      if (characterId == null || characterId.isEmpty) {
        return const <MemoryItem>[];
      }
      return repository.recall(RecallQuery(characterId: characterId));
    });
  }
}

/// L3: habits for the selected character.
final AsyncNotifierProvider<HabitNotifier, HabitProfile?> habitProvider =
    AsyncNotifierProvider<HabitNotifier, HabitProfile?>(HabitNotifier.new);

class HabitNotifier extends AsyncNotifier<HabitProfile?> {
  @override
  Future<HabitProfile?> build() async {
    final characterId = ref.watch(activeCharacterIdProvider);
    if (characterId == null || characterId.isEmpty) {
      return null;
    }
    final repository = await ref.watch(habitRepositoryProvider.future);
    return repository.resolve(characterId);
  }

  Future<void> save(HabitProfile profile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = await ref.read(habitRepositoryProvider.future);
      await repository.save(profile);
      return repository.resolve(profile.characterId);
    });
  }
}

/// L3: voice profile (timbre + tone) persisted as a settings document.
final AsyncNotifierProvider<VoiceToneNotifier, VoiceProfile?> voiceToneProvider =
    AsyncNotifierProvider<VoiceToneNotifier, VoiceProfile?>(VoiceToneNotifier.new);

class VoiceToneNotifier extends AsyncNotifier<VoiceProfile?> {
  @override
  Future<VoiceProfile?> build() async {
    final characterId = ref.watch(activeCharacterIdProvider);
    if (characterId == null || characterId.isEmpty) {
      return null;
    }
    final storage = await ref.watch(voiceProfileStoreProvider.future);
    final rows = await storage.readCollection(COLLECTION_VOICE_PROFILES);
    for (final row in rows) {
      if (row['characterId'] == characterId) {
        return VoiceProfile.fromJson(row);
      }
    }
    return null;
  }

  Future<void> save(VoiceProfile profile) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final storage = await ref.read(voiceProfileStoreProvider.future);
      final rows = await storage.readCollection(COLLECTION_VOICE_PROFILES);
      final updated = <Map<String, Object?>>[
        ...rows.where((row) => row['characterId'] != profile.characterId),
        profile.toJson(),
      ];
      await storage.writeCollection(COLLECTION_VOICE_PROFILES, updated);
      return profile;
    });
  }
}

/// L3: unlock state machine. Missing conditions always resolve to locked.
final AsyncNotifierProvider<UnlockNotifier, UnlockDecision?> unlockProvider =
    AsyncNotifierProvider<UnlockNotifier, UnlockDecision?>(UnlockNotifier.new);

class UnlockNotifier extends AsyncNotifier<UnlockDecision?> {
  @override
  Future<UnlockDecision?> build() async {
    final target = ref.watch(activeUnlockTargetProvider);
    final repository = await ref.watch(unlockRepositoryProvider.future);
    final state = await repository.statusOf(target);
    return UnlockDecision(
      target: target,
      status: state.status,
      reason: state.status == UnlockStatus.unlocked
          ? 'unlocked'
          : 'fallbackUnlockLocked',
      evaluatedAt: state.updatedAt,
    );
  }

  Future<void> evaluate(UnlockCondition? condition) async {
    state = const AsyncLoading();
    final target = ref.read(activeUnlockTargetProvider);
    try {
      final repository = await ref.read(unlockRepositoryProvider.future);
      final decision = await repository.evaluate(
        UnlockContext(target: target, condition: condition),
      );
      state = AsyncData(decision);
    } on Object {
      // Read failure keeps the target locked and never grants access.
      state = AsyncData(
        UnlockDecision(
          target: target,
          status: UnlockStatus.locked,
          reason: 'fallbackUnlockLocked',
          evaluatedAt: DateTime.now(),
        ),
      );
    }
  }
}

/// L3: general settings document.
final AsyncNotifierProvider<SettingsNotifier, AppSettings> settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  static const String _settingKey = 'app_settings';

  @override
  Future<AppSettings> build() async {
    final storage = await ref.watch(storageServiceProvider.future);
    final setting = await storage.readSetting(_settingKey);
    if (setting == null) {
      return const AppSettings();
    }
    return AppSettings.fromJson(setting);
  }

  Future<void> setLocale(String locale) async =>
      _write((current) => AppSettings(
            locale: locale,
            activePersonaPreset: current.activePersonaPreset,
          ));

  Future<void> setPersonaPreset(String? preset) async =>
      _write((current) => AppSettings(
            locale: current.locale,
            activePersonaPreset: preset,
          ));

  Future<void> _write(AppSettings Function(AppSettings current) mutate) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final storage = await ref.read(storageServiceProvider.future);
      final next = mutate(state.value ?? const AppSettings());
      await storage.writeSetting(_settingKey, next.toJson());
      return next;
    });
  }
}
