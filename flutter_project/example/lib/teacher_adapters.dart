import 'package:foundation/foundation.dart';

import 'teacher_interaction_strategy.dart';

/// Adapter bundle injected by the derived app: all ports delegate to the local
/// baseline, except the interaction strategy which is replaced by teaching mode.
final class TeacherAdapters implements FoundationAdapters {
  TeacherAdapters(this._base);

  final LocalAdapters _base;

  static Future<TeacherAdapters> create() async {
    final storage = await SharedPreferencesJsonStorage.create();
    return TeacherAdapters(LocalAdapters(storage));
  }

  @override
  AudioInputPort get audioInput => _base.audioInput;

  @override
  AudioOutputPort get audioOutput => _base.audioOutput;

  @override
  ReplyGeneratorPort get replyGenerator => _base.replyGenerator;

  @override
  TimbrePort get timbre => _base.timbre;

  @override
  TonePort get tone => _base.tone;

  @override
  MemoryPort get memory => _base.memory;

  @override
  CharacterPort get characters => _base.characters;

  @override
  HabitPort get habits => _base.habits;

  @override
  UnlockPolicyPort get unlockPolicy => _base.unlockPolicy;

  @override
  InteractionStrategy get interactionStrategy =>
      const TeacherInteractionStrategy();

  /// Orchestrator assembled outside foundation with the injected strategy.
  VoiceInteractionPort buildSession() {
    return LocalVoiceInteractionPort(
      replyGenerator: replyGenerator,
      audioInput: audioInput,
      audioOutput: audioOutput,
      memory: memory,
      timbre: timbre,
      tone: tone,
      characters: characters,
      habits: habits,
      strategy: interactionStrategy,
    );
  }
}
