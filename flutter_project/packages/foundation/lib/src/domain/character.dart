/// Persona presets that derived apps can extend without changing core entities.
enum PersonaType {
  lover,
  caregiver,
  teacher,
  friend,
  custom;

  static PersonaType fromWire(String? value) {
    for (final preset in PersonaType.values) {
      if (preset.name == value) {
        return preset;
      }
    }
    return PersonaType.custom;
  }
}

/// Origin of a character card inside the reference app.
enum CharacterType {
  preset,
  custom,
  demo;

  static CharacterType fromWire(String? value) {
    for (final kind in CharacterType.values) {
      if (kind.name == value) {
        return kind;
      }
    }
    return CharacterType.custom;
  }
}

/// Immutable character card carrying the six persona elements plus extension slots.
final class CharacterCard {
  const CharacterCard({
    required this.id,
    required this.name,
    required this.personality,
    required this.toneRef,
    required this.backstory,
    required this.relationshipSetting,
    required this.goals,
    required this.taboos,
    required this.personaType,
    this.type = CharacterType.custom,
    this.extendedFields,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String personality;
  final String toneRef;
  final String backstory;
  final String relationshipSetting;
  final String goals;
  final String taboos;
  final PersonaType personaType;
  final CharacterType type;

  /// Stable extension point for derived apps; core code never reads specific keys.
  final Map<String, Object?>? extendedFields;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        'personality': personality,
        'toneRef': toneRef,
        'backstory': backstory,
        'relationshipSetting': relationshipSetting,
        'goals': goals,
        'taboos': taboos,
        'personaType': personaType.name,
        'type': type.name,
        if (extendedFields != null) 'extendedFields': extendedFields,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory CharacterCard.fromJson(Map<String, Object?> json) {
    final rawFields = json['extendedFields'];
    return CharacterCard(
      id: json['id'] as String,
      name: json['name'] as String,
      personality: json['personality'] as String,
      toneRef: json['toneRef'] as String,
      backstory: json['backstory'] as String,
      relationshipSetting: json['relationshipSetting'] as String,
      goals: json['goals'] as String,
      taboos: json['taboos'] as String,
      personaType: PersonaType.fromWire(json['personaType'] as String?),
      type: CharacterType.fromWire(json['type'] as String?),
      extendedFields: rawFields == null
          ? null
          : Map<String, Object?>.from(rawFields as Map<Object?, Object?>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
