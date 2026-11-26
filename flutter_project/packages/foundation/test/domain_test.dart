import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';

void main() {
  group('domain value objects', () {
    test('character card round-trips the six elements and extension fields', () {
      final now = DateTime.utc(2026, 11, 27);
      final card = CharacterCard(
        id: 'c1',
        name: 'Mentor',
        personality: 'Patient',
        toneRef: 'calm',
        backstory: 'Teacher',
        relationshipSetting: 'Teacher',
        goals: 'Explain',
        taboos: 'No ridicule',
        personaType: PersonaType.teacher,
        type: CharacterType.preset,
        extendedFields: const <String, Object?>{'style': 'socratic'},
        createdAt: now,
        updatedAt: now,
      );

      final restored = CharacterCard.fromJson(card.toJson());

      expect(restored.id, 'c1');
      expect(restored.personaType, PersonaType.teacher);
      expect(restored.type, CharacterType.preset);
      expect(restored.extendedFields?['style'], 'socratic');
      expect(restored.createdAt, now);
    });

    test('unknown enum wire values fall back to safe defaults', () {
      expect(PersonaType.fromWire('missing'), PersonaType.custom);
      expect(CharacterType.fromWire('missing'), CharacterType.custom);
      expect(MemoryCategory.fromWire('missing'), MemoryCategory.interactionHistory);
      expect(MemoryStatus.fromWire('missing'), MemoryStatus.active);
      expect(UnlockStatus.fromWire('missing'), UnlockStatus.locked);
      expect(SessionMode.fromWire('missing'), SessionMode.demo);
    });

    test('memory item keeps five categories, space and status', () {
      final now = DateTime.utc(2026, 11, 27);
      final item = MemoryItem(
        id: 'm1',
        characterId: 'c1',
        spaceId: 'intimate',
        category: MemoryCategory.userFact,
        content: 'Likes tea',
        sourceSessionId: 's1',
        status: MemoryStatus.corrected,
        createdAt: now,
        updatedAt: now,
      );
      final restored = MemoryItem.fromJson(item.toJson());
      expect(restored.category, MemoryCategory.userFact);
      expect(restored.spaceId, 'intimate');
      expect(restored.status, MemoryStatus.corrected);
      expect(MemoryCategory.values.map((c) => c.wireValue), containsAll(<String>[
        'user_fact',
        'relationship_state',
        'emotion_preference',
        'interaction_history',
        'character_experience',
      ]));
    });

    test('voice profile keeps timbre and tone independent', () {
      final profile = VoiceProfile(
        id: 'v1',
        characterId: 'c1',
        voiceId: 'system-default',
        voiceParams: const <String, Object?>{'rate': 1.2},
        toneId: 'gentle',
        toneParams: const <String, Object?>{'warmth': 0.8},
      );
      final restored = VoiceProfile.fromJson(profile.toJson());
      expect(restored.voiceParams?['rate'], 1.2);
      expect(restored.toneParams?['warmth'], 0.8);
      expect(restored.toneId, 'gentle');
    });

    test('habit profile keeps two habit lists', () {
      final profile = HabitProfile(
        id: 'h1',
        characterId: 'c1',
        characterHabits: <HabitEntry>[
          HabitEntry(
            id: 'e1',
            kind: HabitKind.characterHabit,
            content: 'Ends with a particle',
          ),
        ],
        userPreferenceHabits: <HabitEntry>[
          HabitEntry(
            id: 'e2',
            kind: HabitKind.userPreference,
            content: 'Prefers nickname',
          ),
        ],
      );
      final restored = HabitProfile.fromJson(profile.toJson());
      expect(restored.characterHabits.single.content, 'Ends with a particle');
      expect(restored.userPreferenceHabits.single.content, 'Prefers nickname');
      expect(HabitProfile.empty('c2').characterHabits, isEmpty);
    });

    test('unlock target has value equality for family providers', () {
      const a = UnlockTarget(
        targetType: UnlockTargetType.character,
        targetId: 'c1',
      );
      const b = UnlockTarget(
        targetType: UnlockTargetType.character,
        targetId: 'c1',
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('session and message round-trip', () {
      final now = DateTime.utc(2026, 11, 27);
      final session = Session(
        id: 's1',
        characterId: 'c1',
        startedAt: now,
        endedAt: now,
        turnsCount: 2,
        mode: SessionMode.full,
      );
      final message = Message(
        id: 'msg1',
        sessionId: 's1',
        role: MessageRole.character,
        contentText: 'hello',
        timestamp: now,
      );
      expect(Session.fromJson(session.toJson()).turnsCount, 2);
      expect(Session.fromJson(session.toJson()).mode, SessionMode.full);
      expect(Message.fromJson(message.toJson()).role, MessageRole.character);
    });
  });
}
