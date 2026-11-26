import 'package:foundation/foundation.dart';

import '../l10n/generated/app_localizations.dart';

/// Enum-to-copy mapping kept in one place so pages never hardcode UI text.
extension FoundationL10nHelpers on AppLocalizations {
  String personaName(PersonaType type) => switch (type) {
        PersonaType.lover => personaLover,
        PersonaType.caregiver => personaCaregiver,
        PersonaType.teacher => personaTeacher,
        PersonaType.friend => personaFriend,
        PersonaType.custom => personaCustom,
      };

  String memoryCategoryName(MemoryCategory category) => switch (category) {
        MemoryCategory.userFact => memCategoryUserFact,
        MemoryCategory.relationshipState => memCategoryRelationship,
        MemoryCategory.emotionPreference => memCategoryEmotion,
        MemoryCategory.interactionHistory => memCategoryHistory,
        MemoryCategory.characterExperience => memCategoryExperience,
      };

  String memoryStatusName(MemoryStatus status) => switch (status) {
        MemoryStatus.active => memStatusActive,
        MemoryStatus.outdated => memStatusOutdated,
        MemoryStatus.corrected => memStatusCorrected,
      };

  String unlockStatusName(UnlockStatus status) => switch (status) {
        UnlockStatus.locked => ulStatusLocked,
        UnlockStatus.evaluating => ulStatusEvaluating,
        UnlockStatus.unlocked => ulStatusUnlocked,
      };
}
