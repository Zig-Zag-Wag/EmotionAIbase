import '../domain/session.dart';
import '../domain/voice_profile.dart';

/// C1 orchestration port. A session is a stream of state events.
abstract interface class VoiceInteractionPort {
  Stream<SessionEvent> runSession(SessionRequest request);

  Future<void> cancel();
}

/// C1 input port (ASR). Failure degrades to text input at the caller.
abstract interface class AudioInputPort {
  Future<bool> requestPermission();

  Stream<RecognitionEvent> startListening({String? locale});

  Future<void> stopListening();
}

/// C1 reply generation port. Character, tone, habits and memories are injected.
abstract interface class ReplyGeneratorPort {
  Future<DialogueReply> generate(DialogueRequest request);
}

/// C1 output port (TTS). Carries resolved timbre and tone.
abstract interface class AudioOutputPort {
  Future<void> speak(VoiceUtterance utterance);

  Future<void> stop();
}
