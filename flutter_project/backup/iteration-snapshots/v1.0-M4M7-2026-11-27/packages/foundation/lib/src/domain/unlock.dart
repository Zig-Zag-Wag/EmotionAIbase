/// Target of an unlock check: a character (C7) or a memory space (C8).
enum UnlockTargetType {
  character('character'),
  memorySpace('memory_space');

  const UnlockTargetType(this.wireValue);

  final String wireValue;

  static UnlockTargetType fromWire(String? value) {
    for (final type in UnlockTargetType.values) {
      if (type.wireValue == value) {
        return type;
      }
    }
    return UnlockTargetType.character;
  }
}

/// Lifecycle status. `evaluating` is a transient UI state, never persisted.
enum UnlockStatus {
  locked('locked'),
  evaluating('evaluating'),
  unlocked('unlocked');

  const UnlockStatus(this.wireValue);

  final String wireValue;

  static UnlockStatus fromWire(String? value) {
    for (final status in UnlockStatus.values) {
      if (status.wireValue == value) {
        return status;
      }
    }
    return UnlockStatus.locked;
  }
}

/// Identity of the thing being unlocked.
final class UnlockTarget {
  const UnlockTarget({
    required this.targetType,
    required this.targetId,
  });

  final UnlockTargetType targetType;
  final String targetId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnlockTarget &&
          other.targetType == targetType &&
          other.targetId == targetId;

  @override
  int get hashCode => Object.hash(targetType, targetId);
}

/// Persisted unlock state for one target.
final class UnlockState {
  const UnlockState({
    required this.id,
    required this.targetType,
    required this.targetId,
    this.conditionRef,
    this.status = UnlockStatus.locked,
    required this.updatedAt,
  });

  final String id;
  final UnlockTargetType targetType;
  final String targetId;
  final String? conditionRef;
  final UnlockStatus status;
  final DateTime updatedAt;

  UnlockTarget get target =>
      UnlockTarget(targetType: targetType, targetId: targetId);

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'targetType': targetType.wireValue,
        'targetId': targetId,
        if (conditionRef != null) 'conditionRef': conditionRef,
        'status': status.wireValue,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UnlockState.fromJson(Map<String, Object?> json) {
    return UnlockState(
      id: json['id'] as String,
      targetType: UnlockTargetType.fromWire(json['targetType'] as String?),
      targetId: json['targetId'] as String,
      conditionRef: json['conditionRef'] as String?,
      status: UnlockStatus.fromWire(json['status'] as String?),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

/// Abstract condition consumed by the policy; its source is injected by derived apps.
sealed class UnlockCondition {
  const UnlockCondition();
}

final class AlwaysLockedCondition extends UnlockCondition {
  const AlwaysLockedCondition();
}

final class AlwaysUnlockedCondition extends UnlockCondition {
  const AlwaysUnlockedCondition();
}

final class PredicateUnlockCondition extends UnlockCondition {
  const PredicateUnlockCondition(this.evaluate);

  final bool Function() evaluate;
}

/// Evaluation input carrying an optional condition from a derived app.
final class UnlockContext {
  const UnlockContext({
    required this.target,
    this.condition,
    this.metadata,
  });

  final UnlockTarget target;
  final UnlockCondition? condition;
  final Map<String, Object?>? metadata;
}

/// Result of an unlock evaluation.
final class UnlockDecision {
  const UnlockDecision({
    required this.target,
    required this.status,
    this.reason,
    required this.evaluatedAt,
  });

  final UnlockTarget target;
  final UnlockStatus status;
  final String? reason;
  final DateTime evaluatedAt;
}
