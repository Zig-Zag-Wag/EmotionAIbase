/// The five fixed memory categories defined by the baseline contract.
enum MemoryCategory {
  userFact('user_fact'),
  relationshipState('relationship_state'),
  emotionPreference('emotion_preference'),
  interactionHistory('interaction_history'),
  characterExperience('character_experience');

  const MemoryCategory(this.wireValue);

  final String wireValue;

  static MemoryCategory fromWire(String? value) {
    for (final category in MemoryCategory.values) {
      if (category.wireValue == value) {
        return category;
      }
    }
    return MemoryCategory.interactionHistory;
  }
}

/// Lifecycle of a memory item.
enum MemoryStatus {
  active('active'),
  outdated('outdated'),
  corrected('corrected');

  const MemoryStatus(this.wireValue);

  final String wireValue;

  static MemoryStatus fromWire(String? value) {
    for (final status in MemoryStatus.values) {
      if (status.wireValue == value) {
        return status;
      }
    }
    return MemoryStatus.active;
  }
}

/// Default policy applied to a memory space while it is locked.
enum MemorySpacePolicy {
  readOnlyWhenLocked('read_only_when_locked'),
  hideWhenLocked('hide_when_locked');

  const MemorySpacePolicy(this.wireValue);

  final String wireValue;

  static MemorySpacePolicy fromWire(String? value) {
    for (final policy in MemorySpacePolicy.values) {
      if (policy.wireValue == value) {
        return policy;
      }
    }
    return MemorySpacePolicy.readOnlyWhenLocked;
  }
}

/// Immutable memory item belonging to one character and one space.
final class MemoryItem {
  const MemoryItem({
    required this.id,
    required this.characterId,
    required this.spaceId,
    required this.category,
    required this.content,
    required this.sourceSessionId,
    this.status = MemoryStatus.active,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String characterId;
  final String spaceId;
  final MemoryCategory category;
  final String content;
  final String sourceSessionId;
  final MemoryStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'characterId': characterId,
        'spaceId': spaceId,
        'category': category.wireValue,
        'content': content,
        'sourceSessionId': sourceSessionId,
        'status': status.wireValue,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MemoryItem.fromJson(Map<String, Object?> json) {
    return MemoryItem(
      id: json['id'] as String,
      characterId: json['characterId'] as String,
      spaceId: json['spaceId'] as String,
      category: MemoryCategory.fromWire(json['category'] as String?),
      content: json['content'] as String,
      sourceSessionId: json['sourceSessionId'] as String,
      status: MemoryStatus.fromWire(json['status'] as String?),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

/// Definition of a memory group (C8 space).
final class MemorySpace {
  const MemorySpace({
    required this.id,
    required this.characterId,
    required this.name,
    this.capacity,
    this.unlockConditionRef,
    this.defaultPolicy = MemorySpacePolicy.readOnlyWhenLocked,
  });

  final String id;
  final String characterId;
  final String name;
  final int? capacity;
  final String? unlockConditionRef;
  final MemorySpacePolicy defaultPolicy;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'characterId': characterId,
        'name': name,
        if (capacity != null) 'capacity': capacity,
        if (unlockConditionRef != null)
          'unlockConditionRef': unlockConditionRef,
        'defaultPolicy': defaultPolicy.wireValue,
      };

  factory MemorySpace.fromJson(Map<String, Object?> json) {
    return MemorySpace(
      id: json['id'] as String,
      characterId: json['characterId'] as String,
      name: json['name'] as String,
      capacity: (json['capacity'] as num?)?.toInt(),
      unlockConditionRef: json['unlockConditionRef'] as String?,
      defaultPolicy:
          MemorySpacePolicy.fromWire(json['defaultPolicy'] as String?),
    );
  }
}

/// Input used to persist a new memory item (no id/timestamps from callers).
final class MemoryDraft {
  const MemoryDraft({
    required this.characterId,
    required this.spaceId,
    required this.category,
    required this.content,
    required this.sourceSessionId,
  });

  final String characterId;
  final String spaceId;
  final MemoryCategory category;
  final String content;
  final String sourceSessionId;
}

/// Filter passed to the memory recall port.
final class RecallQuery {
  const RecallQuery({
    required this.characterId,
    this.spaceId,
    this.categories,
    this.limit = 20,
  });

  final String characterId;
  final String? spaceId;
  final List<MemoryCategory>? categories;
  final int limit;
}
