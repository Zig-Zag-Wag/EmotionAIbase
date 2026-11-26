import '../ports/audio_ports.dart';
import '../ports/memory_port.dart';
import '../ports/profile_ports.dart';
import '../ports/unlock_ports.dart';

/// Placeholder bundle for derived apps that plug in real API adapters.
/// No endpoint, Key or protocol is assumed here; every access fails fast.
final class RemoteAdapters implements FoundationAdapters {
  static const String _message =
      'RemoteAdapters is a skeleton; implement the port with a real adapter.';

  @override
  AudioInputPort get audioInput => throw UnimplementedError(_message);

  @override
  AudioOutputPort get audioOutput => throw UnimplementedError(_message);

  @override
  ReplyGeneratorPort get replyGenerator => throw UnimplementedError(_message);

  @override
  TimbrePort get timbre => throw UnimplementedError(_message);

  @override
  TonePort get tone => throw UnimplementedError(_message);

  @override
  MemoryPort get memory => throw UnimplementedError(_message);

  @override
  CharacterPort get characters => throw UnimplementedError(_message);

  @override
  HabitPort get habits => throw UnimplementedError(_message);

  @override
  UnlockPolicyPort get unlockPolicy => throw UnimplementedError(_message);

  @override
  InteractionStrategy get interactionStrategy =>
      throw UnimplementedError(_message);
}
