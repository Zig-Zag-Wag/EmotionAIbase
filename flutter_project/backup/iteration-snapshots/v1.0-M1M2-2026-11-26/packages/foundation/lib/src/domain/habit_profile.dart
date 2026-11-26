/// Kind of a habit entry: character style vs. user preference.
enum HabitKind {
  characterHabit,
  userPreference;

  static HabitKind fromWire(String? value) {
    for (final kind in HabitKind.values) {
      if (kind.name == value) {
        return kind;
      }
    }
    return HabitKind.characterHabit;
  }
}

/// A single habit entry bound to a character.
final class HabitEntry {
  const HabitEntry({
    required this.id,
    required this.kind,
    required this.content,
    this.triggerCondition,
    this.priority = 0,
  });

  final String id;
  final HabitKind kind;
  final String content;

  // TODO: Trigger-condition syntax is pending product confirmation.
  final String? triggerCondition;

  // TODO: Conflict priority rules are pending product confirmation.
  final int priority;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'kind': kind.name,
        'content': content,
        if (triggerCondition != null) 'triggerCondition': triggerCondition,
        'priority': priority,
      };

  factory HabitEntry.fromJson(Map<String, Object?> json) {
    return HabitEntry(
      id: json['id'] as String,
      kind: HabitKind.fromWire(json['kind'] as String?),
      content: json['content'] as String,
      triggerCondition: json['triggerCondition'] as String?,
      priority: (json['priority'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Habits bound to one character, split into two independently managed lists.
final class HabitProfile {
  const HabitProfile({
    required this.id,
    required this.characterId,
    this.characterHabits = const <HabitEntry>[],
    this.userPreferenceHabits = const <HabitEntry>[],
    this.priority,
  });

  final String id;
  final String characterId;
  final List<HabitEntry> characterHabits;
  final List<HabitEntry> userPreferenceHabits;

  // TODO: Conflict priority between the two lists is pending confirmation.
  final int? priority;

  factory HabitProfile.empty(String characterId) {
    return HabitProfile(
      id: 'habits-$characterId',
      characterId: characterId,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'characterId': characterId,
        'characterHabits':
            characterHabits.map((entry) => entry.toJson()).toList(),
        'userPreferenceHabits':
            userPreferenceHabits.map((entry) => entry.toJson()).toList(),
        if (priority != null) 'priority': priority,
      };

  factory HabitProfile.fromJson(Map<String, Object?> json) {
    return HabitProfile(
      id: json['id'] as String,
      characterId: json['characterId'] as String,
      characterHabits: _readEntries(json['characterHabits']),
      userPreferenceHabits: _readEntries(json['userPreferenceHabits']),
      priority: (json['priority'] as num?)?.toInt(),
    );
  }

  static List<HabitEntry> _readEntries(Object? raw) {
    if (raw is! List<Object?>) {
      return const <HabitEntry>[];
    }
    return raw
        .whereType<Map<Object?, Object?>>()
        .map((row) => HabitEntry.fromJson(Map<String, Object?>.from(row)))
        .toList(growable: false);
  }
}
