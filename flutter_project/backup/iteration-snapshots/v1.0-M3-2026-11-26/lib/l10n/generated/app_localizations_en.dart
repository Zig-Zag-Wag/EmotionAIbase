// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonAppName => 'Foundation Reference';

  @override
  String get commonBack => 'Back';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonNotAvailable => 'This screen arrives in a later module.';

  @override
  String commonItemsCount(Object count) {
    return '$count item(s)';
  }

  @override
  String get pageOverview => 'Capability Overview';

  @override
  String get pageSession => 'Voice Session';

  @override
  String get pageCharacters => 'Characters';

  @override
  String get pageCharacterEditor => 'Character Editor';

  @override
  String get pageVoiceTone => 'Voice & Tone';

  @override
  String get pageHabits => 'Habit Settings';

  @override
  String get pageMemory => 'Memory Space';

  @override
  String get pageUnlocks => 'Unlock Management';

  @override
  String get pageSettings => 'Settings';

  @override
  String get pageExtensionGuide => 'Extension Guide';

  @override
  String get pageNotFound => 'Page Not Found';

  @override
  String get capabilityVoiceSession => 'Voice Session';

  @override
  String get capabilityTimbre => 'Timbre';

  @override
  String get capabilityMemory => 'Memory';

  @override
  String get capabilityCharacter => 'Character';

  @override
  String get capabilityTone => 'Tone';

  @override
  String get capabilityHabits => 'Habits';

  @override
  String get capabilityCharacterUnlock => 'Character Unlock';

  @override
  String get capabilityMemoryUnlock => 'Memory Space Unlock';

  @override
  String get adapterLocal => 'Local (no key needed)';

  @override
  String get adapterRemote => 'Real adapter';

  @override
  String get adapterDegraded => 'Degraded';

  @override
  String get personaLover => 'Lover';

  @override
  String get personaCaregiver => 'Caregiver';

  @override
  String get personaTeacher => 'Teacher';

  @override
  String get personaFriend => 'Friend';

  @override
  String get personaCustom => 'Custom';

  @override
  String get fallbackLoading => 'Loading...';

  @override
  String get fallbackEmptyCharacters =>
      'No characters yet. Create one to start.';

  @override
  String get fallbackEmptyMemories =>
      'No memories yet. Chat a little to build them.';

  @override
  String get fallbackEmptySpaces => 'No memory spaces yet.';

  @override
  String get fallbackEmptyMessages => 'No messages yet.';

  @override
  String get fallbackErrorGeneric => 'Something went wrong. Please retry.';

  @override
  String get fallbackNetworkUnavailable =>
      'Network unavailable - using local data.';

  @override
  String get fallbackAdapterLocalFailed =>
      'The local capability failed. You can still type.';

  @override
  String get fallbackAdapterRemoteFailed =>
      'Switched to the local implementation.';

  @override
  String get fallbackPermissionMicrophoneDenied =>
      'Mic access denied. You can still type.';

  @override
  String get fallbackUnlockLocked => 'Locked. View unlock conditions.';

  @override
  String get fallbackExportFailed => 'Export failed. Your local data is safe.';

  @override
  String get fallbackConfigInvalid =>
      'Invalid setting. Reverted to the default.';

  @override
  String get fallbackNotFoundTitle => 'Nothing here';

  @override
  String get fallbackNotFoundMessage =>
      'This route does not exist. Go back to the overview.';
}
