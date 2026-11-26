import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';

import 'support/in_memory_storage.dart';

CharacterCard _card() {
  final now = DateTime.utc(2026, 11, 27);
  return CharacterCard(
    id: 'c1',
    name: 'Mentor',
    personality: 'Patient',
    toneRef: 'gentle',
    backstory: 'Teacher',
    relationshipSetting: 'Teacher',
    goals: 'Explain',
    taboos: 'No ridicule',
    personaType: PersonaType.teacher,
    type: CharacterType.preset,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('local data adapters', () {
    test('character port performs CRUD', () async {
      final storage = InMemoryStorage();
      final port = LocalCharacterPort(storage);
      final card = _card();

      await port.upsert(card);
      expect((await port.getById('c1'))?.name, 'Mentor');
      expect(await port.listAll(), hasLength(1));

      await port.upsert(
        CharacterCard(
          id: 'c1',
          name: ' renamed ',
          personality: card.personality,
          toneRef: card.toneRef,
          backstory: card.backstory,
          relationshipSetting: card.relationshipSetting,
          goals: card.goals,
          taboos: card.taboos,
          personaType: card.personaType,
          createdAt: card.createdAt,
          updatedAt: card.updatedAt,
        ),
      );
      expect(await port.listAll(), hasLength(1));
      expect((await port.getById('c1'))?.name, ' renamed ');

      await port.delete('c1');
      expect(await port.listAll(), isEmpty);
      expect(await port.getById('c1'), isNull);
    });

    test('memory port writes, recalls, marks outdated and self-corrects', () async {
      final storage = InMemoryStorage();
      final port = LocalMemoryPort(storage);
      await port.remember(
        const MemoryDraft(
          characterId: 'c1',
          spaceId: 'default',
          category: MemoryCategory.userFact,
          content: 'Likes tea',
          sourceSessionId: 's1',
        ),
      );
      await port.remember(
        const MemoryDraft(
          characterId: 'c2',
          spaceId: 'default',
          category: MemoryCategory.userFact,
          content: 'Other character',
          sourceSessionId: 's2',
        ),
      );

      var items = await port.recall(const RecallQuery(characterId: 'c1'));
      expect(items, hasLength(1));
      expect(items.single.content, 'Likes tea');

      final id = items.single.id;
      await port.markOutdated(id);
      items = await port.recall(const RecallQuery(characterId: 'c1'));
      expect(items.single.status, MemoryStatus.outdated);

      await port.selfCorrect(id, 'Likes coffee');
      items = await port.recall(
        const RecallQuery(
          characterId: 'c1',
          categories: <MemoryCategory>[MemoryCategory.userFact],
        ),
      );
      expect(items.single.content, 'Likes coffee');
      expect(items.single.status, MemoryStatus.corrected);

      expect(
        await port.recall(const RecallQuery(characterId: 'c1', spaceId: 'other')),
        isEmpty,
      );
    });

    test('memory snapshot export and import are lossless', () async {
      final storage = InMemoryStorage();
      final port = LocalMemoryPort(storage);
      await port.remember(
        const MemoryDraft(
          characterId: 'c1',
          spaceId: 'default',
          category: MemoryCategory.interactionHistory,
          content: 'turn 1',
          sourceSessionId: 's1',
        ),
      );
      final json = await port.exportSnapshot();
      expect(json, contains('turn 1'));

      await port.importSnapshot(json);
      expect(await port.recall(const RecallQuery(characterId: 'c1')), hasLength(1));
    });

    test('habit port resolves a stored profile or an empty one', () async {
      final storage = InMemoryStorage();
      final port = LocalHabitPort(storage);
      expect((await port.resolve('c1')).characterHabits, isEmpty);

      final profile = HabitProfile(
        id: 'h1',
        characterId: 'c1',
        characterHabits: <HabitEntry>[
          HabitEntry(
            id: 'e1',
            kind: HabitKind.characterHabit,
            content: 'Uses a particle',
          ),
        ],
      );
      await port.save(profile);
      expect((await port.resolve('c1')).characterHabits.single.content,
          'Uses a particle');
    });
  });

  group('unlock state machine', () {
    test('missing condition stays locked; conditions drive status', () async {
      final storage = InMemoryStorage();
      final port = LocalUnlockPolicyPort(storage);
      const target = UnlockTarget(
        targetType: UnlockTargetType.character,
        targetId: 'c1',
      );

      final missing = await port.evaluate(const UnlockContext(target: target));
      expect(missing.status, UnlockStatus.locked);
      expect((await port.statusOf(target)).status, UnlockStatus.locked);

      final unlocked = await port.evaluate(
        const UnlockContext(
          target: target,
          condition: AlwaysUnlockedCondition(),
        ),
      );
      expect(unlocked.status, UnlockStatus.unlocked);
      expect((await port.statusOf(target)).status, UnlockStatus.unlocked);

      final locked = await port.evaluate(
        const UnlockContext(
          target: target,
          condition: AlwaysLockedCondition(),
        ),
      );
      expect(locked.status, UnlockStatus.locked);
      expect((await port.statusOf(target)).status, UnlockStatus.locked);
    });

    test('predicate condition is evaluated from the caller', () async {
      final port = LocalUnlockPolicyPort(InMemoryStorage());
      const target = UnlockTarget(
        targetType: UnlockTargetType.memorySpace,
        targetId: 'space1',
      );
      final decision = await port.evaluate(
        UnlockContext(
          target: target,
          condition: PredicateUnlockCondition(() => true),
        ),
      );
      expect(decision.status, UnlockStatus.unlocked);
      expect(decision.reason, 'Condition satisfied.');
    });
  });

  group('local voice adapters', () {
    test('timbre and tone resolve defaults and stored overrides', () async {
      final storage = InMemoryStorage();
      final timbre = LocalTimbrePort(storage);
      final tone = LocalTonePort(storage);

      expect((await timbre.resolve('c1')).id, DEFAULT_TIMBRE_ID);
      expect((await tone.resolve('c1')).id, DEFAULT_TONE_ID);

      await storage.writeCollection('voice_profiles', <Map<String, Object?>>[
        <String, Object?>{
          'id': 'v1',
          'characterId': 'c1',
          'voiceId': 'custom-voice',
          'toneId': 'cheerful',
        },
      ]);
      expect((await timbre.resolve('c1')).id, 'custom-voice');
      expect((await tone.resolve('c1')).id, 'cheerful');
      expect(LocalTonePort.defaults.length, greaterThanOrEqualTo(3));
    });

    test('scripted reply includes character, habit and memory context', () async {
      const generator = LocalReplyGeneratorPort();
      final reply = await generator.generate(
        DialogueRequest(
          sessionId: 's1',
          characterId: 'c1',
          userText: 'hello',
          toneId: 'gentle',
          character: _card(),
          habits: HabitProfile(
            id: 'h1',
            characterId: 'c1',
            characterHabits: <HabitEntry>[
              HabitEntry(
                id: 'e1',
                kind: HabitKind.characterHabit,
                content: 'uses a particle',
              ),
            ],
          ),
          recalledMemories: <MemoryItem>[
            MemoryItem(
              id: 'm1',
              characterId: 'c1',
              spaceId: 'default',
              category: MemoryCategory.userFact,
              content: 'Likes tea',
              sourceSessionId: 's0',
              createdAt: DateTime.utc(2026),
              updatedAt: DateTime.utc(2026),
            ),
          ],
        ),
      );
      expect(reply.text, contains('Mentor'));
      expect(reply.text, contains('uses a particle'));
      expect(reply.text, contains('I recall 1 detail(s).'));
    });

    test('voice interaction emits the full session state machine and stores memory',
        () async {
      final storage = InMemoryStorage();
      final characters = LocalCharacterPort(storage);
      await characters.upsert(_card());
      final memory = LocalMemoryPort(storage);
      final port = LocalVoiceInteractionPort(
        replyGenerator: const LocalReplyGeneratorPort(),
        audioInput: LocalAudioInputPort(),
        audioOutput: LocalAudioOutputPort(),
        memory: memory,
        timbre: LocalTimbrePort(storage),
        tone: LocalTonePort(storage),
        characters: characters,
        habits: LocalHabitPort(storage),
        strategy: const LocalInteractionStrategy(),
      );

      final events = await port
          .runSession(
            SessionRequest(
              sessionId: 's1',
              characterId: 'c1',
              initialUserText: 'hello',
            ),
          )
          .toList();

      expect(events, isA<List<SessionEvent>>());
      expect(events.first, isA<SessionLoading>());
      expect(events.whereType<SessionListening>(), isNotEmpty);
      expect(events.whereType<SessionReplyReady>(), isNotEmpty);
      expect(events.whereType<SessionSpeaking>(), isNotEmpty);
      expect(events.last, isA<SessionDone>());
      expect(
        (await memory.recall(const RecallQuery(characterId: 'c1'))).length,
        1,
      );
    });

    test('remote adapters stay a skeleton and fail fast', () {
      final remote = RemoteAdapters();
      expect(() => remote.audioInput, throwsUnimplementedError);
      expect(() => remote.replyGenerator, throwsUnimplementedError);
      expect(() => remote.interactionStrategy, throwsUnimplementedError);
    });

    test('local bundle exposes all ports and the orchestrator', () async {
      final adapters = LocalAdapters(InMemoryStorage());
      expect(adapters.characters, isA<CharacterPort>());
      expect(adapters.memory, isA<MemoryPort>());
      expect(adapters.unlockPolicy, isA<UnlockPolicyPort>());
      expect(adapters.interactionStrategy, isA<InteractionStrategy>());
      expect(adapters.voiceInteraction, isA<VoiceInteractionPort>());
      await adapters.voiceInteraction.cancel();
    });
  });
}
