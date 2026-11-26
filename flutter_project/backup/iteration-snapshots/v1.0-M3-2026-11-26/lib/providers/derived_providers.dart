import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

import 'adapter_state.dart';
import 'domain_notifiers.dart';
import 'infrastructure_providers.dart';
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
