import '../../domain/unlock.dart';
import '../../domain/voice_profile.dart';
import '../../ports/profile_ports.dart';
import '../../ports/unlock_ports.dart';
import '../../storage/storage_service.dart';
import 'local_defaults.dart';
import 'local_json.dart';

/// C2 timbre resolution: stored voice id falls back to the system default.
final class LocalTimbrePort implements TimbrePort {
  LocalTimbrePort(this._storage);

  final StorageService _storage;

  static const List<TimbreProfile> defaults = <TimbreProfile>[
    TimbreProfile(
      id: DEFAULT_TIMBRE_ID,
      label: 'System Default',
      isDefault: true,
    ),
  ];

  @override
  List<TimbreProfile> get availableTimbres => defaults;

  @override
  Future<TimbreProfile> resolve(String characterId) async {
    final rows = await _storage.readCollection(COLLECTION_VOICE_PROFILES);
    for (final row in rows) {
      if (row['characterId'] != characterId) {
        continue;
      }
      final voiceId = row['voiceId'] as String?;
      if (voiceId == null || voiceId.isEmpty) {
        break;
      }
      for (final timbre in defaults) {
        if (timbre.id == voiceId) {
          return timbre;
        }
      }
      return TimbreProfile(
        id: voiceId,
        label: voiceId,
        params: readParams(row['voiceParams']),
      );
    }
    return defaults.first;
  }
}

/// C5 tone resolution: independent from timbre, with a gentle default.
final class LocalTonePort implements TonePort {
  LocalTonePort(this._storage);

  final StorageService _storage;

  static const List<ToneProfile> defaults = <ToneProfile>[
    ToneProfile(id: DEFAULT_TONE_ID, label: 'Gentle', isDefault: true),
    ToneProfile(id: 'cheerful', label: 'Cheerful'),
    ToneProfile(id: 'calm', label: 'Calm'),
  ];

  @override
  List<ToneProfile> get availableTones => defaults;

  @override
  Future<ToneProfile> resolve(String characterId) async {
    final rows = await _storage.readCollection(COLLECTION_VOICE_PROFILES);
    for (final row in rows) {
      if (row['characterId'] != characterId) {
        continue;
      }
      final toneId = row['toneId'] as String?;
      if (toneId == null || toneId.isEmpty) {
        break;
      }
      for (final tone in defaults) {
        if (tone.id == toneId) {
          return tone;
        }
      }
      return ToneProfile(
        id: toneId,
        label: toneId,
        params: readParams(row['toneParams']),
      );
    }
    return defaults.first;
  }
}

/// C7 / C8 unlock state machine. Conditions come from callers, never from billing.
final class LocalUnlockPolicyPort implements UnlockPolicyPort {
  LocalUnlockPolicyPort(this._storage);

  final StorageService _storage;

  @override
  Future<UnlockDecision> evaluate(UnlockContext context) async {
    final status = _decide(context.condition);
    final now = DateTime.now();
    final state = UnlockState(
      id: _stateId(context.target),
      targetType: context.target.targetType,
      targetId: context.target.targetId,
      conditionRef: _conditionRef(context.condition),
      status: status,
      updatedAt: now,
    );
    await _persist(state);
    return UnlockDecision(
      target: context.target,
      status: status,
      reason: status == UnlockStatus.unlocked
          ? 'Condition satisfied.'
          : 'Condition missing or not satisfied.',
      evaluatedAt: now,
    );
  }

  @override
  Future<UnlockState> statusOf(UnlockTarget target) async {
    final rows = await _storage.readCollection(COLLECTION_UNLOCK_STATES);
    for (final row in rows) {
      if (row['targetId'] == target.targetId &&
          row['targetType'] == target.targetType.wireValue) {
        return UnlockState.fromJson(row);
      }
    }
    return UnlockState(
      id: _stateId(target),
      targetType: target.targetType,
      targetId: target.targetId,
      status: UnlockStatus.locked,
      updatedAt: DateTime.now(),
    );
  }

  UnlockStatus _decide(UnlockCondition? condition) {
    if (condition == null) {
      return UnlockStatus.locked;
    }
    return switch (condition) {
      AlwaysLockedCondition() => UnlockStatus.locked,
      AlwaysUnlockedCondition() => UnlockStatus.unlocked,
      PredicateUnlockCondition() =>
        condition.evaluate() ? UnlockStatus.unlocked : UnlockStatus.locked,
    };
  }

  String? _conditionRef(UnlockCondition? condition) => switch (condition) {
        null => null,
        AlwaysLockedCondition() => 'always_locked',
        AlwaysUnlockedCondition() => 'always_unlocked',
        PredicateUnlockCondition() => 'predicate',
      };

  String _stateId(UnlockTarget target) =>
      'unlock-${target.targetType.wireValue}-${target.targetId}';

  Future<void> _persist(UnlockState state) async {
    final rows = await _storage.readCollection(COLLECTION_UNLOCK_STATES);
    final updated = <Map<String, Object?>>[
      ...rows.where((row) => row['id'] != state.id),
      state.toJson(),
    ];
    await _storage.writeCollection(COLLECTION_UNLOCK_STATES, updated);
  }
}
