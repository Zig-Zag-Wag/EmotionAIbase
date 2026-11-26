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
  String get commonCreate => 'Create';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonAll => 'All';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonPreview => 'Preview';

  @override
  String get commonLanguage => 'Language';

  @override
  String get commonEnglish => 'English';

  @override
  String get commonChinese => 'Chinese';

  @override
  String get commonPreset => 'Preset';

  @override
  String get commonCustom => 'Custom';

  @override
  String get commonDemo => 'Demo';

  @override
  String get commonName => 'Name';

  @override
  String commonItemsCount(Object count) {
    return '$count item(s)';
  }

  @override
  String get commonUnsavedChanges => 'You have unsaved changes. Discard them?';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get commonKeepEditing => 'Keep editing';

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
  String get capDescVoice => 'ASR - reply - TTS loop';

  @override
  String get capDescTimbre => 'Per-character voice identity';

  @override
  String get capDescMemory => 'Five categories, recall and export';

  @override
  String get capDescCharacter => 'Six-element persona card';

  @override
  String get capDescTone => 'Speaking style, separate from voice';

  @override
  String get capDescHabits => 'Catchphrases and preferences';

  @override
  String get capDescCharacterUnlock => 'Configurable character access';

  @override
  String get capDescMemoryUnlock => 'Space capacity and grouping';

  @override
  String get adapterLocal => 'Local (no key needed)';

  @override
  String get adapterRemote => 'Real adapter';

  @override
  String get adapterDegraded => 'Degraded';

  @override
  String get overviewHeroTitle => 'Eight capabilities, wired end to end';

  @override
  String get overviewHeroSubtitle => 'Reference implementation v2';

  @override
  String get overviewAdapterCard => 'Active adapter';

  @override
  String get overviewGuideLink => 'View the extension guide';

  @override
  String get overviewStatusReady => 'Ready';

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
  String get charFilterAll => 'All personas';

  @override
  String get charLocked => 'Locked';

  @override
  String get charEnter => 'Enter';

  @override
  String get charDeleteConfirm =>
      'Delete this character? This cannot be undone.';

  @override
  String get charEmptyTitle => 'No characters yet';

  @override
  String get editorNew => 'New Character';

  @override
  String get editorEdit => 'Edit Character';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldPersonality => 'Personality';

  @override
  String get fieldToneRef => 'Tone of voice';

  @override
  String get fieldBackstory => 'Backstory';

  @override
  String get fieldRelationship => 'Relationship';

  @override
  String get fieldGoals => 'Goals';

  @override
  String get fieldTaboos => 'Taboos';

  @override
  String get editorPersonaPresets => 'Persona presets';

  @override
  String get editorExtendedFields => 'Derived-app extension fields';

  @override
  String get editorLinkedSettings => 'Linked settings';

  @override
  String get editorRequired => 'Name is required';

  @override
  String get editorSaveFailed => 'Could not save. Your draft is kept.';

  @override
  String get editorNameHint => 'e.g. Xiaoyu';

  @override
  String get sessionListening => 'Listening...';

  @override
  String get sessionProcessing => 'Thinking...';

  @override
  String get sessionSpeaking => 'Speaking...';

  @override
  String get sessionIdle => 'Tap the mic or type a message';

  @override
  String get sessionDone => 'Done';

  @override
  String sessionAudioPaths(Object asr, Object tts) {
    return 'audio: TTS $tts / ASR $asr';
  }

  @override
  String get sessionOn => 'on';

  @override
  String get sessionOff => 'off';

  @override
  String get sessionInterrupt => 'Interrupt';

  @override
  String get sessionMicStart => 'Start listening';

  @override
  String get sessionMicStop => 'Stop listening';

  @override
  String get sessionTypeHint => 'Type a message';

  @override
  String get sessionSend => 'Send';

  @override
  String get sessionNoCharacter => 'Create a character first';

  @override
  String get sessionTtsDegraded => 'TTS unavailable - text only';

  @override
  String get sessionAsrDegraded => 'Mic unavailable - type instead';

  @override
  String get sessionTimbreTone => 'Voice & tone';

  @override
  String get memSpaceDefault => 'Default space';

  @override
  String get memSpaceIntimate => 'Intimate space (locked)';

  @override
  String get memFilterAll => 'All categories';

  @override
  String get memCategoryUserFact => 'User fact';

  @override
  String get memCategoryRelationship => 'Relationship';

  @override
  String get memCategoryEmotion => 'Emotion';

  @override
  String get memCategoryHistory => 'History';

  @override
  String get memCategoryExperience => 'Character';

  @override
  String get memStatusActive => 'Active';

  @override
  String get memStatusOutdated => 'Outdated';

  @override
  String get memStatusCorrected => 'Corrected';

  @override
  String get memSource => 'Source session';

  @override
  String memSummary(Object count) {
    return 'Current space: $count item(s)';
  }

  @override
  String get memMarkOutdated => 'Mark outdated';

  @override
  String get memSelfCorrect => 'Self-correct';

  @override
  String get memSelfCorrectHint => 'Corrected content';

  @override
  String get memExport => 'Export';

  @override
  String get memExportSheet => 'Choose export scope';

  @override
  String get memExportAll => 'All data';

  @override
  String get memExportCurrent => 'Current space';

  @override
  String get memGenerate => 'Generate JSON';

  @override
  String get memCopyJson => 'Copy JSON';

  @override
  String get memLocked => 'Locked space';

  @override
  String get memExportCharacters => 'Characters';

  @override
  String get setLanguage => 'Language';

  @override
  String get setAdapter => 'Adapter mode';

  @override
  String get setAdapterHint =>
      'Real adapters are provided by derived apps; the base needs no key.';

  @override
  String get setPersonaPreset => 'Default persona preset';

  @override
  String get setDeleteData => 'Delete all local data';

  @override
  String get setDeleteConfirm =>
      'Delete all local characters, memories and settings?';

  @override
  String get setAbout => 'Reference implementation v2 - Flutter 3.44.9';

  @override
  String get setVoiceToneLink => 'Voice & tone settings';

  @override
  String get setHabitsLink => 'Habit settings';

  @override
  String get setGuideLink => 'Extension points';

  @override
  String get setRemoteFallbackHint =>
      'Real adapter failed - using local implementation.';

  @override
  String get vtTimbre => 'Timbre';

  @override
  String get vtTone => 'Tone';

  @override
  String get vtVoice => 'Voice';

  @override
  String get vtSystemDefault => 'System default';

  @override
  String get vtRate => 'Speech rate';

  @override
  String get vtPitch => 'Pitch';

  @override
  String get vtPreview => 'Preview';

  @override
  String get vtSeparationHint =>
      'Timbre and tone are stored independently for each character.';

  @override
  String get vtGentle => 'Gentle';

  @override
  String get vtCheerful => 'Cheerful';

  @override
  String get vtCalm => 'Calm';

  @override
  String get vtNoCharacter => 'Select a character first';

  @override
  String get hbCharacterHabits => 'Character habits';

  @override
  String get hbUserPrefs => 'User preference habits';

  @override
  String get hbAdd => 'Add habit';

  @override
  String get hbInputHint => 'Habit content';

  @override
  String get hbConflict => 'Duplicate entries skipped (lower priority).';

  @override
  String get hbSyncHint => 'User preferences sync to memory (C3).';

  @override
  String get hbEmpty => 'No habits yet';

  @override
  String get ulCharacters => 'Characters';

  @override
  String get ulSpaces => 'Memory spaces';

  @override
  String get ulStatusLocked => 'Locked';

  @override
  String get ulStatusUnlocked => 'Unlocked';

  @override
  String get ulStatusEvaluating => 'Evaluating...';

  @override
  String get ulConditionAlwaysLocked => 'Always locked (example)';

  @override
  String get ulConditionAlwaysUnlocked => 'Always unlocked (example)';

  @override
  String get ulDemoToggle => 'Demo condition toggle';

  @override
  String get ulDemoSatisfied => 'Condition satisfied';

  @override
  String get ulDemoUnsatisfied => 'Condition not met';

  @override
  String get ulDetail => 'Details';

  @override
  String get ulNoPaywallHint =>
      'The base never implements billing; conditions come from derived apps.';

  @override
  String get ulTargetCharacter => 'Character';

  @override
  String get ulTargetSpace => 'Space';

  @override
  String get ulMechanism => 'Mechanism only - no purchase';

  @override
  String get guideHero => 'Derive your own app from the foundation';

  @override
  String get guideDelivery => 'Delivery: foundation package + reference app';

  @override
  String get guidePortMap => 'Capability to port mapping';

  @override
  String get guideStable => 'Stable extension points';

  @override
  String get guideUnstable => 'Do not change';

  @override
  String get guideSteps => 'Four steps to derive an app';

  @override
  String get guideEntry => 'Import foundation.dart as the single entry';

  @override
  String get guidePersonas => 'Persona examples';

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
