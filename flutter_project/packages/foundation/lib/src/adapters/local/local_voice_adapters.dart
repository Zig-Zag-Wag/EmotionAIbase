import 'dart:async';

import '../../domain/memory.dart';
import '../../domain/session.dart';
import '../../domain/voice_profile.dart';
import '../../ports/audio_ports.dart';
import '../../ports/memory_port.dart';
import '../../ports/profile_ports.dart';
import '../../ports/unlock_ports.dart';
import 'local_defaults.dart';

/// Local ASR stub: a controlled stream fed by text, never a real microphone.
final class LocalAudioInputPort implements AudioInputPort {
  StreamController<RecognitionEvent> _controller =
      StreamController<RecognitionEvent>.broadcast();

  bool _listening = false;

  bool get isListening => _listening;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Stream<RecognitionEvent> startListening({String? locale}) {
    if (_controller.isClosed) {
      _controller = StreamController<RecognitionEvent>.broadcast();
    }
    _listening = true;
    return _controller.stream;
  }

  @override
  Future<void> stopListening() async {
    _listening = false;
  }

  /// Text fallback used by the scripted local chain.
  void submitText(String text) {
    if (!_controller.isClosed) {
      _controller.add(RecognitionFinal(text));
    }
  }

  Future<void> dispose() async {
    _listening = false;
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}

/// Local TTS stub: keeps the last utterance but produces no audio.
final class LocalAudioOutputPort implements AudioOutputPort {
  VoiceUtterance? _lastUtterance;

  VoiceUtterance? get lastUtterance => _lastUtterance;

  @override
  Future<void> speak(VoiceUtterance utterance) async {
    _lastUtterance = utterance;
  }

  @override
  Future<void> stop() async {
    _lastUtterance = null;
  }
}

/// Deterministic scripted replies; no network and no model dependency.
final class LocalReplyGeneratorPort implements ReplyGeneratorPort {
  const LocalReplyGeneratorPort();

  @override
  Future<DialogueReply> generate(DialogueRequest request) async {
    final name = request.character?.name ?? 'Companion';
    final habits = request.habits;
    final habitLine = habits != null && habits.characterHabits.isNotEmpty
        ? ' [${habits.characterHabits.first.content}]'
        : '';
    final memoryLine = request.recalledMemories.isEmpty
        ? ''
        : ' I recall ${request.recalledMemories.length} detail(s).';
    return DialogueReply(
      text: '$name: ${request.userText}$habitLine$memoryLine',
      characterId: request.characterId,
      toneId: request.toneId,
    );
  }
}

/// Default scripted conversation strategy. Derived apps can replace it.
final class LocalInteractionStrategy implements InteractionStrategy {
  const LocalInteractionStrategy({this.defaultToneId = DEFAULT_TONE_ID});

  final String defaultToneId;

  @override
  DialogueRequest buildRequest(DialogueContext context) {
    return DialogueRequest(
      sessionId: context.sessionId,
      characterId: context.characterId,
      userText: context.userText,
      toneId: defaultToneId,
      character: context.character,
      habits: context.habits,
      recalledMemories: context.recalledMemories,
      locale: context.locale,
    );
  }
}

/// C1 orchestrator: loads context, generates a reply, speaks and persists memory.
final class LocalVoiceInteractionPort implements VoiceInteractionPort {
  LocalVoiceInteractionPort({
    required this.replyGenerator,
    required this.audioInput,
    required this.audioOutput,
    required this.memory,
    required this.timbre,
    required this.tone,
    required this.characters,
    required this.habits,
    required this.strategy,
  });

  final ReplyGeneratorPort replyGenerator;
  final AudioInputPort audioInput;
  final AudioOutputPort audioOutput;
  final MemoryPort memory;
  final TimbrePort timbre;
  final TonePort tone;
  final CharacterPort characters;
  final HabitPort habits;
  final InteractionStrategy strategy;

  bool _cancelled = false;

  @override
  Future<void> cancel() async {
    _cancelled = true;
    await audioInput.stopListening();
    await audioOutput.stop();
  }

  @override
  Stream<SessionEvent> runSession(SessionRequest request) async* {
    _cancelled = false;
    yield const SessionLoading();
    try {
      final character = await characters.getById(request.characterId);
      final habitProfile = await habits.resolve(request.characterId);
      final recalled = await memory.recall(
        RecallQuery(characterId: request.characterId, limit: 5),
      );
      if (_cancelled) {
        return;
      }
      yield const SessionListening();

      final userText = request.initialUserText?.trim() ?? '';
      final dialogueRequest = strategy.buildRequest(
        DialogueContext(
          sessionId: request.sessionId,
          characterId: request.characterId,
          userText: userText,
          character: character,
          habits: habitProfile,
          recalledMemories: recalled,
          locale: request.locale,
        ),
      );
      final reply = await replyGenerator.generate(dialogueRequest);
      if (_cancelled) {
        return;
      }
      yield SessionReplyReady(reply);

      final utterance = VoiceUtterance(
        text: reply.text,
        timbre: await timbre.resolve(request.characterId),
        tone: await tone.resolve(request.characterId),
        locale: request.locale,
      );
      try {
        await audioOutput.speak(utterance);
      } on Object {
        // Audio failure degrades to text-only; the chain keeps running.
      }
      yield SessionSpeaking(utterance);

      try {
        await memory.remember(
          MemoryDraft(
            characterId: request.characterId,
            spaceId: 'default',
            category: MemoryCategory.interactionHistory,
            content: 'User: $userText | Reply: ${reply.text}',
            sourceSessionId: request.sessionId,
          ),
        );
      } on Object {
        // Memory failure keeps the session in a no-memory state.
      }

      final now = DateTime.now();
      yield SessionDone(
        Session(
          id: request.sessionId,
          characterId: request.characterId,
          startedAt: now,
          endedAt: now,
          turnsCount: 1,
          mode: request.mode,
        ),
      );
    } on Object catch (error) {
      yield SessionError('$error');
    }
  }
}
