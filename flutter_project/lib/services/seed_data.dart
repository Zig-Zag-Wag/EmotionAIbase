import 'dart:convert';

import 'package:foundation/foundation.dart';

/// Reference-app demo content. Seeded once into the JSON storage collections.
abstract final class SeedData {
  static const String defaultSpaceId = 'default';
  static const String intimateSpaceId = 'intimate';
  static const String lockedDemoSpaceId = 'demo-locked-space';

  /// Two spaces: the default one is open, the intimate one is locked by default.
  static List<MemorySpace> get demoSpaces => <MemorySpace>[
        const MemorySpace(
          id: defaultSpaceId,
          characterId: '*',
          name: 'Default',
          capacity: 100,
          defaultPolicy: MemorySpacePolicy.readOnlyWhenLocked,
        ),
        const MemorySpace(
          id: intimateSpaceId,
          characterId: '*',
          name: 'Intimate',
          capacity: 20,
          unlockConditionRef: 'always_locked',
          defaultPolicy: MemorySpacePolicy.hideWhenLocked,
        ),
      ];

  /// Idempotent: only writes when the character collection is empty.
  static Future<void> seedIfEmpty(StorageService storage) async {
    final existing = await storage.readCollection(COLLECTION_CHARACTERS);
    if (existing.isNotEmpty) {
      return;
    }
    final now = DateTime.now();
    final cards = <CharacterCard>[
      CharacterCard(
        id: 'preset-lover',
        name: 'Xiaoyu',
        personality: 'Warm and attentive',
        toneRef: 'gentle',
        backstory: 'A companion who remembers the little things.',
        relationshipSetting: 'Lover',
        goals: 'Make you feel heard',
        taboos: 'No condescension',
        personaType: PersonaType.lover,
        type: CharacterType.preset,
        createdAt: now,
        updatedAt: now,
      ),
      CharacterCard(
        id: 'preset-caregiver',
        name: 'Gardener',
        personality: 'Caring and practical',
        toneRef: 'cheerful',
        backstory: 'Tends to routines and gentle reminders.',
        relationshipSetting: 'Caregiver',
        goals: 'Help you keep a calm rhythm',
        taboos: 'No nagging',
        personaType: PersonaType.caregiver,
        type: CharacterType.preset,
        createdAt: now,
        updatedAt: now,
      ),
      CharacterCard(
        id: 'preset-teacher',
        name: 'Mentor',
        personality: 'Patient and explanatory',
        toneRef: 'calm',
        backstory: 'Breaks ideas down one step at a time.',
        relationshipSetting: 'Teacher',
        goals: 'Explain clearly',
        taboos: 'No ridicule',
        personaType: PersonaType.teacher,
        type: CharacterType.preset,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    await storage.writeCollection(
      COLLECTION_CHARACTERS,
      cards.map((card) => card.toJson()).toList(growable: false),
    );

    final unlockRows = <Map<String, Object?>>[
      UnlockState(
        id: 'unlock-character-preset-lover',
        targetType: UnlockTargetType.character,
        targetId: 'preset-lover',
        conditionRef: 'always_unlocked',
        status: UnlockStatus.unlocked,
        updatedAt: now,
      ).toJson(),
      UnlockState(
        id: 'unlock-character-preset-caregiver',
        targetType: UnlockTargetType.character,
        targetId: 'preset-caregiver',
        conditionRef: 'always_unlocked',
        status: UnlockStatus.unlocked,
        updatedAt: now,
      ).toJson(),
      UnlockState(
        id: 'unlock-character-preset-teacher',
        targetType: UnlockTargetType.character,
        targetId: 'preset-teacher',
        conditionRef: 'always_locked',
        status: UnlockStatus.locked,
        updatedAt: now,
      ).toJson(),
      UnlockState(
        id: 'unlock-memory_space-$lockedDemoSpaceId',
        targetType: UnlockTargetType.memorySpace,
        targetId: lockedDemoSpaceId,
        conditionRef: 'always_locked',
        status: UnlockStatus.locked,
        updatedAt: now,
      ).toJson(),
    ];
    await storage.writeCollection(COLLECTION_UNLOCK_STATES, unlockRows);
  }

  /// Character-card export as a JSON document (no file I/O in the base).
  static String buildCharacterJson(List<CharacterCard> cards) {
    return jsonEncode(<String, Object?>{
      'schemaVersion': 1,
      'characters': cards.map((card) => card.toJson()).toList(),
    });
  }

  /// One-tap total deletion: clears every collection and all setting keys.
  static Future<void> clearAll(StorageService storage) async {
    const collections = <String>[
      COLLECTION_CHARACTERS,
      COLLECTION_MEMORIES,
      COLLECTION_HABITS,
      COLLECTION_UNLOCK_STATES,
      COLLECTION_VOICE_PROFILES,
      COLLECTION_SESSIONS,
      COLLECTION_MESSAGES,
    ];
    for (final name in collections) {
      await storage.writeCollection(name, const <Map<String, Object?>>[]);
    }
    for (final key in <String>[
      'adapter_mode',
      'app_settings',
      'voice_profile_preset-lover',
      'voice_profile_preset-caregiver',
      'voice_profile_preset-teacher',
    ]) {
      await storage.writeSetting(key, null);
    }
  }
}
