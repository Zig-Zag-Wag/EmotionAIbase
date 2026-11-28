import '../ports/audio_ports.dart';
import '../ports/memory_port.dart';
import '../ports/profile_ports.dart';
import '../ports/unlock_ports.dart';
import '../storage/shared_preferences_json_storage.dart';
import '../storage/storage_service.dart';
import 'local/local_data_adapters.dart';
import 'local/local_profile_adapters.dart';
import 'local/local_voice_adapters.dart';

/// Default runnable bundle: scripted replies, JSON storage, no Key and no network.
/// `base` allows derived apps to extend it while replacing a single port.
base class LocalAdapters implements FoundationAdapters {
  LocalAdapters(
    this.storage, {
    AudioInputPort? audioInput,
    AudioOutputPort? audioOutput,
    ReplyGeneratorPort? replyGenerator,
  })  : audioInput = audioInput ?? LocalAudioInputPort(),
        audioOutput = audioOutput ?? LocalAudioOutputPort(),
        replyGenerator = replyGenerator ?? const LocalReplyGeneratorPort(),
        timbre = LocalTimbrePort(storage),
        tone = LocalTonePort(storage),
        memory = LocalMemoryPort(storage),
        characters = LocalCharacterPort(storage),
        habits = LocalHabitPort(storage),
        unlockPolicy = LocalUnlockPolicyPort(storage),
        interactionStrategy = const LocalInteractionStrategy() {
    voiceInteraction = LocalVoiceInteractionPort(
      replyGenerator: replyGenerator ?? const LocalReplyGeneratorPort(),
      audioInput: this.audioInput,
      audioOutput: this.audioOutput,
      memory: memory,
      timbre: timbre,
      tone: tone,
      characters: characters,
      habits: habits,
      strategy: interactionStrategy,
    );
  }

  /// Async constructor for the default SharedPreferences-backed storage.
  static Future<LocalAdapters> create() async {
    final storage = await SharedPreferencesJsonStorage.create();
    return LocalAdapters(storage);
  }

  final StorageService storage;

  @override
  final AudioInputPort audioInput;

  @override
  final AudioOutputPort audioOutput;

  @override
  final ReplyGeneratorPort replyGenerator;

  @override
  final TimbrePort timbre;

  @override
  final TonePort tone;

  @override
  final MemoryPort memory;

  @override
  final CharacterPort characters;

  @override
  final HabitPort habits;

  @override
  final UnlockPolicyPort unlockPolicy;

  @override
  final InteractionStrategy interactionStrategy;

  /// C1 orchestrator; kept on the concrete class so the port bundle stays exact.
  late final VoiceInteractionPort voiceInteraction;

  /// Typed access to the local-only text fallback on the input port.
  LocalAudioInputPort? get localAudioInput =>
      audioInput is LocalAudioInputPort ? audioInput as LocalAudioInputPort : null;
}
