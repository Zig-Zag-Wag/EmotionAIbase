import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import 'infrastructure_providers.dart';

/// L2 repositories: thin port projections; CRUD lives in foundation adapters.
final FutureProvider<CharacterPort> characterRepositoryProvider =
    FutureProvider<CharacterPort>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  return runtime.bundle.characters;
});

final FutureProvider<MemoryPort> memoryRepositoryProvider =
    FutureProvider<MemoryPort>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  return runtime.bundle.memory;
});

final FutureProvider<HabitPort> habitRepositoryProvider =
    FutureProvider<HabitPort>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  return runtime.bundle.habits;
});

final FutureProvider<UnlockPolicyPort> unlockRepositoryProvider =
    FutureProvider<UnlockPolicyPort>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  return runtime.bundle.unlockPolicy;
});

final FutureProvider<List<TimbreProfile>> availableTimbresProvider =
    FutureProvider<List<TimbreProfile>>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  return runtime.bundle.timbre.availableTimbres;
});

final FutureProvider<List<ToneProfile>> availableTonesProvider =
    FutureProvider<List<ToneProfile>>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  return runtime.bundle.tone.availableTones;
});

/// C1 orchestrator is exposed by the concrete local bundle only.
final FutureProvider<VoiceInteractionPort> sessionPortProvider =
    FutureProvider<VoiceInteractionPort>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  final bundle = runtime.bundle;
  if (bundle is LocalAdapters) {
    return bundle.voiceInteraction;
  }
  throw StateError('VoiceInteractionPort is unavailable for this bundle.');
});

/// Voice/tone profiles are stored as a setting document (no dedicated port yet).
final FutureProvider<StorageService> voiceProfileStoreProvider =
    FutureProvider<StorageService>((ref) {
  return ref.watch(storageServiceProvider.future);
});
