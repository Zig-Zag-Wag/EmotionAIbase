import 'audio_ports.dart';
import 'memory_port.dart';
import 'profile_ports.dart';
import '../domain/session.dart';
import '../domain/unlock.dart';

/// C7 / C8 unlock policy port. Conditions are injected, never monetized here.
abstract interface class UnlockPolicyPort {
  Future<UnlockDecision> evaluate(UnlockContext context);

  Future<UnlockState> statusOf(UnlockTarget target);
}

/// Replaceable conversation strategy (scripted / task / teaching / companion).
abstract interface class InteractionStrategy {
  DialogueRequest buildRequest(DialogueContext context);
}

/// Bundle injected through Riverpod; swapping bundles switches all capabilities.
abstract interface class FoundationAdapters {
  AudioInputPort get audioInput;
  AudioOutputPort get audioOutput;
  ReplyGeneratorPort get replyGenerator;
  TimbrePort get timbre;
  TonePort get tone;
  MemoryPort get memory;
  CharacterPort get characters;
  HabitPort get habits;
  UnlockPolicyPort get unlockPolicy;
  InteractionStrategy get interactionStrategy;
}
