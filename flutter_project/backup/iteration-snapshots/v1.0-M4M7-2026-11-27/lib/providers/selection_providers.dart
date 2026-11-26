import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundation/foundation.dart';

/// Currently selected character, shared by all capability pages.
final NotifierProvider<ActiveCharacterNotifier, String?> activeCharacterIdProvider =
    NotifierProvider<ActiveCharacterNotifier, String?>(
  ActiveCharacterNotifier.new,
);

class ActiveCharacterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? characterId) => state = characterId;
}

/// Currently displayed memory space (C8 grouping).
final NotifierProvider<ActiveSpaceNotifier, String> activeSpaceIdProvider =
    NotifierProvider<ActiveSpaceNotifier, String>(ActiveSpaceNotifier.new);

class ActiveSpaceNotifier extends Notifier<String> {
  @override
  String build() => 'default';

  void select(String spaceId) => state = spaceId;
}

/// Explicit target selected on the unlock page; overrides the implicit one.
final NotifierProvider<UnlockTargetOverrideNotifier, UnlockTarget?>
    unlockTargetOverrideProvider =
    NotifierProvider<UnlockTargetOverrideNotifier, UnlockTarget?>(
  UnlockTargetOverrideNotifier.new,
);

class UnlockTargetOverrideNotifier extends Notifier<UnlockTarget?> {
  @override
  UnlockTarget? build() => null;

  void select(UnlockTarget target) => state = target;
}

/// Target used by unlock pages; falls back to a demo locked space.
final Provider<UnlockTarget> activeUnlockTargetProvider = Provider<UnlockTarget>((ref) {
  final explicit = ref.watch(unlockTargetOverrideProvider);
  if (explicit != null) {
    return explicit;
  }
  final characterId = ref.watch(activeCharacterIdProvider);
  if (characterId != null && characterId.isNotEmpty) {
    return UnlockTarget(
      targetType: UnlockTargetType.character,
      targetId: characterId,
    );
  }
  return const UnlockTarget(
    targetType: UnlockTargetType.memorySpace,
    targetId: 'demo-locked-space',
  );
});
