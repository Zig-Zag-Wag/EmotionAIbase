import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import '../services/seed_data.dart';
import 'adapter_state.dart';
import 'domain_notifiers.dart';
import 'infrastructure_providers.dart';
import 'repository_providers.dart';
import 'selection_providers.dart';

/// L4: read-only projection of the character list for pickers.
final FutureProvider<List<CharacterCard>> availableCharactersProvider =
    FutureProvider<List<CharacterCard>>((ref) async {
  final characters = await ref.watch(characterListProvider.future);
  return List<CharacterCard>.unmodifiable(characters);
});

/// L4: memories in the currently active space.
final FutureProvider<List<MemoryItem>> currentSpaceMemoriesProvider =
    FutureProvider<List<MemoryItem>>((ref) async {
  final spaceId = ref.watch(activeSpaceIdProvider);
  final memories = await ref.watch(memoryProvider.future);
  return memories.where((item) => item.spaceId == spaceId).toList(growable: false);
});

/// L4: voice profile for the selected character.
final FutureProvider<VoiceProfile?> currentVoiceProfileProvider =
    FutureProvider<VoiceProfile?>((ref) {
  return ref.watch(voiceToneProvider.future);
});

/// L4: adapter state for status chips; never exposes a failed remote bundle.
final Provider<AdapterStatus> adapterStatusProvider = Provider<AdapterStatus>((ref) {
  final runtime = ref.watch(resolvedAdapterProvider).value;
  return runtime?.status ?? AdapterStatus.local;
});

/// L4: human-readable adapter label key, mapped to ARB by the UI layer.
final Provider<String> adapterLabelKeyProvider = Provider<String>((ref) {
  switch (ref.watch(adapterStatusProvider)) {
    case AdapterStatus.local:
      return 'adapterLocal';
    case AdapterStatus.remote:
      return 'adapterRemote';
    case AdapterStatus.degraded:
      return 'adapterDegraded';
  }
});

/// L4: whether the selected character is unlocked.
final Provider<bool> activeCharacterUnlockedProvider = Provider<bool>((ref) {
  final decision = ref.watch(unlockProvider).value;
  return decision?.status == UnlockStatus.unlocked;
});

/// L4: active audio input port for the session mic toggle.
final FutureProvider<AudioInputPort> audioInputPortProvider =
    FutureProvider<AudioInputPort>((ref) async {
  final runtime = await ref.watch(resolvedAdapterProvider.future);
  return runtime.bundle.audioInput;
});

/// L4: demo memory spaces exposed by the reference app.
final Provider<List<MemorySpace>> demoMemorySpacesProvider =
    Provider<List<MemorySpace>>((ref) => SeedData.demoSpaces);

/// L4: single character card for the editor.
final characterByIdProvider =
    FutureProvider.family<CharacterCard?, String>((ref, id) async {
  final repository = await ref.watch(characterRepositoryProvider.future);
  return repository.getById(id);
});

/// L4: persisted unlock status for an arbitrary target (C7 / C8).
final unlockStatusForProvider =
    FutureProvider.family<UnlockStatus, UnlockTarget>((ref, target) async {
  final repository = await ref.watch(unlockRepositoryProvider.future);
  final state = await repository.statusOf(target);
  return state.status;
});
