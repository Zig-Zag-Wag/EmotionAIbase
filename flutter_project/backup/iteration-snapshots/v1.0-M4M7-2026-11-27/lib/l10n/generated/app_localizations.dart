import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @commonAppName.
  ///
  /// In en, this message translates to:
  /// **'Foundation Reference'**
  String get commonAppName;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This screen arrives in a later module.'**
  String get commonNotAvailable;

  /// No description provided for @commonCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get commonCreate;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get commonPreview;

  /// No description provided for @commonLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get commonLanguage;

  /// No description provided for @commonEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get commonEnglish;

  /// No description provided for @commonChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get commonChinese;

  /// No description provided for @commonPreset.
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get commonPreset;

  /// No description provided for @commonCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get commonCustom;

  /// No description provided for @commonDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get commonDemo;

  /// No description provided for @commonName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commonName;

  /// Generic count with an ICU placeholder.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s)'**
  String commonItemsCount(Object count);

  /// No description provided for @commonUnsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Discard them?'**
  String get commonUnsavedChanges;

  /// No description provided for @commonDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get commonDiscard;

  /// No description provided for @commonKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get commonKeepEditing;

  /// No description provided for @pageOverview.
  ///
  /// In en, this message translates to:
  /// **'Capability Overview'**
  String get pageOverview;

  /// No description provided for @pageSession.
  ///
  /// In en, this message translates to:
  /// **'Voice Session'**
  String get pageSession;

  /// No description provided for @pageCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get pageCharacters;

  /// No description provided for @pageCharacterEditor.
  ///
  /// In en, this message translates to:
  /// **'Character Editor'**
  String get pageCharacterEditor;

  /// No description provided for @pageVoiceTone.
  ///
  /// In en, this message translates to:
  /// **'Voice & Tone'**
  String get pageVoiceTone;

  /// No description provided for @pageHabits.
  ///
  /// In en, this message translates to:
  /// **'Habit Settings'**
  String get pageHabits;

  /// No description provided for @pageMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory Space'**
  String get pageMemory;

  /// No description provided for @pageUnlocks.
  ///
  /// In en, this message translates to:
  /// **'Unlock Management'**
  String get pageUnlocks;

  /// No description provided for @pageSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get pageSettings;

  /// No description provided for @pageExtensionGuide.
  ///
  /// In en, this message translates to:
  /// **'Extension Guide'**
  String get pageExtensionGuide;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFound;

  /// No description provided for @capabilityVoiceSession.
  ///
  /// In en, this message translates to:
  /// **'Voice Session'**
  String get capabilityVoiceSession;

  /// No description provided for @capabilityTimbre.
  ///
  /// In en, this message translates to:
  /// **'Timbre'**
  String get capabilityTimbre;

  /// No description provided for @capabilityMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get capabilityMemory;

  /// No description provided for @capabilityCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get capabilityCharacter;

  /// No description provided for @capabilityTone.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get capabilityTone;

  /// No description provided for @capabilityHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get capabilityHabits;

  /// No description provided for @capabilityCharacterUnlock.
  ///
  /// In en, this message translates to:
  /// **'Character Unlock'**
  String get capabilityCharacterUnlock;

  /// No description provided for @capabilityMemoryUnlock.
  ///
  /// In en, this message translates to:
  /// **'Memory Space Unlock'**
  String get capabilityMemoryUnlock;

  /// No description provided for @capDescVoice.
  ///
  /// In en, this message translates to:
  /// **'ASR - reply - TTS loop'**
  String get capDescVoice;

  /// No description provided for @capDescTimbre.
  ///
  /// In en, this message translates to:
  /// **'Per-character voice identity'**
  String get capDescTimbre;

  /// No description provided for @capDescMemory.
  ///
  /// In en, this message translates to:
  /// **'Five categories, recall and export'**
  String get capDescMemory;

  /// No description provided for @capDescCharacter.
  ///
  /// In en, this message translates to:
  /// **'Six-element persona card'**
  String get capDescCharacter;

  /// No description provided for @capDescTone.
  ///
  /// In en, this message translates to:
  /// **'Speaking style, separate from voice'**
  String get capDescTone;

  /// No description provided for @capDescHabits.
  ///
  /// In en, this message translates to:
  /// **'Catchphrases and preferences'**
  String get capDescHabits;

  /// No description provided for @capDescCharacterUnlock.
  ///
  /// In en, this message translates to:
  /// **'Configurable character access'**
  String get capDescCharacterUnlock;

  /// No description provided for @capDescMemoryUnlock.
  ///
  /// In en, this message translates to:
  /// **'Space capacity and grouping'**
  String get capDescMemoryUnlock;

  /// No description provided for @adapterLocal.
  ///
  /// In en, this message translates to:
  /// **'Local (no key needed)'**
  String get adapterLocal;

  /// No description provided for @adapterRemote.
  ///
  /// In en, this message translates to:
  /// **'Real adapter'**
  String get adapterRemote;

  /// No description provided for @adapterDegraded.
  ///
  /// In en, this message translates to:
  /// **'Degraded'**
  String get adapterDegraded;

  /// No description provided for @overviewHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Eight capabilities, wired end to end'**
  String get overviewHeroTitle;

  /// No description provided for @overviewHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reference implementation v2'**
  String get overviewHeroSubtitle;

  /// No description provided for @overviewAdapterCard.
  ///
  /// In en, this message translates to:
  /// **'Active adapter'**
  String get overviewAdapterCard;

  /// No description provided for @overviewGuideLink.
  ///
  /// In en, this message translates to:
  /// **'View the extension guide'**
  String get overviewGuideLink;

  /// No description provided for @overviewStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get overviewStatusReady;

  /// No description provided for @personaLover.
  ///
  /// In en, this message translates to:
  /// **'Lover'**
  String get personaLover;

  /// No description provided for @personaCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get personaCaregiver;

  /// No description provided for @personaTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get personaTeacher;

  /// No description provided for @personaFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get personaFriend;

  /// No description provided for @personaCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get personaCustom;

  /// No description provided for @charFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All personas'**
  String get charFilterAll;

  /// No description provided for @charLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get charLocked;

  /// No description provided for @charEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get charEnter;

  /// No description provided for @charDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this character? This cannot be undone.'**
  String get charDeleteConfirm;

  /// No description provided for @charEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No characters yet'**
  String get charEmptyTitle;

  /// No description provided for @editorNew.
  ///
  /// In en, this message translates to:
  /// **'New Character'**
  String get editorNew;

  /// No description provided for @editorEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Character'**
  String get editorEdit;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldPersonality.
  ///
  /// In en, this message translates to:
  /// **'Personality'**
  String get fieldPersonality;

  /// No description provided for @fieldToneRef.
  ///
  /// In en, this message translates to:
  /// **'Tone of voice'**
  String get fieldToneRef;

  /// No description provided for @fieldBackstory.
  ///
  /// In en, this message translates to:
  /// **'Backstory'**
  String get fieldBackstory;

  /// No description provided for @fieldRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get fieldRelationship;

  /// No description provided for @fieldGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get fieldGoals;

  /// No description provided for @fieldTaboos.
  ///
  /// In en, this message translates to:
  /// **'Taboos'**
  String get fieldTaboos;

  /// No description provided for @editorPersonaPresets.
  ///
  /// In en, this message translates to:
  /// **'Persona presets'**
  String get editorPersonaPresets;

  /// No description provided for @editorExtendedFields.
  ///
  /// In en, this message translates to:
  /// **'Derived-app extension fields'**
  String get editorExtendedFields;

  /// No description provided for @editorLinkedSettings.
  ///
  /// In en, this message translates to:
  /// **'Linked settings'**
  String get editorLinkedSettings;

  /// No description provided for @editorRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get editorRequired;

  /// No description provided for @editorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your draft is kept.'**
  String get editorSaveFailed;

  /// No description provided for @editorNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Xiaoyu'**
  String get editorNameHint;

  /// No description provided for @sessionListening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get sessionListening;

  /// No description provided for @sessionProcessing.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get sessionProcessing;

  /// No description provided for @sessionSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking...'**
  String get sessionSpeaking;

  /// No description provided for @sessionIdle.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic or type a message'**
  String get sessionIdle;

  /// No description provided for @sessionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get sessionDone;

  /// No description provided for @sessionAudioPaths.
  ///
  /// In en, this message translates to:
  /// **'audio: TTS {tts} / ASR {asr}'**
  String sessionAudioPaths(Object asr, Object tts);

  /// No description provided for @sessionOn.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get sessionOn;

  /// No description provided for @sessionOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get sessionOff;

  /// No description provided for @sessionInterrupt.
  ///
  /// In en, this message translates to:
  /// **'Interrupt'**
  String get sessionInterrupt;

  /// No description provided for @sessionMicStart.
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get sessionMicStart;

  /// No description provided for @sessionMicStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get sessionMicStop;

  /// No description provided for @sessionTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get sessionTypeHint;

  /// No description provided for @sessionSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sessionSend;

  /// No description provided for @sessionNoCharacter.
  ///
  /// In en, this message translates to:
  /// **'Create a character first'**
  String get sessionNoCharacter;

  /// No description provided for @sessionTtsDegraded.
  ///
  /// In en, this message translates to:
  /// **'TTS unavailable - text only'**
  String get sessionTtsDegraded;

  /// No description provided for @sessionAsrDegraded.
  ///
  /// In en, this message translates to:
  /// **'Mic unavailable - type instead'**
  String get sessionAsrDegraded;

  /// No description provided for @sessionTimbreTone.
  ///
  /// In en, this message translates to:
  /// **'Voice & tone'**
  String get sessionTimbreTone;

  /// No description provided for @memSpaceDefault.
  ///
  /// In en, this message translates to:
  /// **'Default space'**
  String get memSpaceDefault;

  /// No description provided for @memSpaceIntimate.
  ///
  /// In en, this message translates to:
  /// **'Intimate space (locked)'**
  String get memSpaceIntimate;

  /// No description provided for @memFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get memFilterAll;

  /// No description provided for @memCategoryUserFact.
  ///
  /// In en, this message translates to:
  /// **'User fact'**
  String get memCategoryUserFact;

  /// No description provided for @memCategoryRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get memCategoryRelationship;

  /// No description provided for @memCategoryEmotion.
  ///
  /// In en, this message translates to:
  /// **'Emotion'**
  String get memCategoryEmotion;

  /// No description provided for @memCategoryHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get memCategoryHistory;

  /// No description provided for @memCategoryExperience.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get memCategoryExperience;

  /// No description provided for @memStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get memStatusActive;

  /// No description provided for @memStatusOutdated.
  ///
  /// In en, this message translates to:
  /// **'Outdated'**
  String get memStatusOutdated;

  /// No description provided for @memStatusCorrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get memStatusCorrected;

  /// No description provided for @memSource.
  ///
  /// In en, this message translates to:
  /// **'Source session'**
  String get memSource;

  /// No description provided for @memSummary.
  ///
  /// In en, this message translates to:
  /// **'Current space: {count} item(s)'**
  String memSummary(Object count);

  /// No description provided for @memMarkOutdated.
  ///
  /// In en, this message translates to:
  /// **'Mark outdated'**
  String get memMarkOutdated;

  /// No description provided for @memSelfCorrect.
  ///
  /// In en, this message translates to:
  /// **'Self-correct'**
  String get memSelfCorrect;

  /// No description provided for @memSelfCorrectHint.
  ///
  /// In en, this message translates to:
  /// **'Corrected content'**
  String get memSelfCorrectHint;

  /// No description provided for @memExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get memExport;

  /// No description provided for @memExportSheet.
  ///
  /// In en, this message translates to:
  /// **'Choose export scope'**
  String get memExportSheet;

  /// No description provided for @memExportAll.
  ///
  /// In en, this message translates to:
  /// **'All data'**
  String get memExportAll;

  /// No description provided for @memExportCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current space'**
  String get memExportCurrent;

  /// No description provided for @memGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate JSON'**
  String get memGenerate;

  /// No description provided for @memCopyJson.
  ///
  /// In en, this message translates to:
  /// **'Copy JSON'**
  String get memCopyJson;

  /// No description provided for @memLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked space'**
  String get memLocked;

  /// No description provided for @memExportCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get memExportCharacters;

  /// No description provided for @setLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get setLanguage;

  /// No description provided for @setAdapter.
  ///
  /// In en, this message translates to:
  /// **'Adapter mode'**
  String get setAdapter;

  /// No description provided for @setAdapterHint.
  ///
  /// In en, this message translates to:
  /// **'Real adapters are provided by derived apps; the base needs no key.'**
  String get setAdapterHint;

  /// No description provided for @setPersonaPreset.
  ///
  /// In en, this message translates to:
  /// **'Default persona preset'**
  String get setPersonaPreset;

  /// No description provided for @setDeleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete all local data'**
  String get setDeleteData;

  /// No description provided for @setDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all local characters, memories and settings?'**
  String get setDeleteConfirm;

  /// No description provided for @setAbout.
  ///
  /// In en, this message translates to:
  /// **'Reference implementation v2 - Flutter 3.44.9'**
  String get setAbout;

  /// No description provided for @setVoiceToneLink.
  ///
  /// In en, this message translates to:
  /// **'Voice & tone settings'**
  String get setVoiceToneLink;

  /// No description provided for @setHabitsLink.
  ///
  /// In en, this message translates to:
  /// **'Habit settings'**
  String get setHabitsLink;

  /// No description provided for @setGuideLink.
  ///
  /// In en, this message translates to:
  /// **'Extension points'**
  String get setGuideLink;

  /// No description provided for @setRemoteFallbackHint.
  ///
  /// In en, this message translates to:
  /// **'Real adapter failed - using local implementation.'**
  String get setRemoteFallbackHint;

  /// No description provided for @vtTimbre.
  ///
  /// In en, this message translates to:
  /// **'Timbre'**
  String get vtTimbre;

  /// No description provided for @vtTone.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get vtTone;

  /// No description provided for @vtVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get vtVoice;

  /// No description provided for @vtSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get vtSystemDefault;

  /// No description provided for @vtRate.
  ///
  /// In en, this message translates to:
  /// **'Speech rate'**
  String get vtRate;

  /// No description provided for @vtPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get vtPitch;

  /// No description provided for @vtPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get vtPreview;

  /// No description provided for @vtSeparationHint.
  ///
  /// In en, this message translates to:
  /// **'Timbre and tone are stored independently for each character.'**
  String get vtSeparationHint;

  /// No description provided for @vtGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get vtGentle;

  /// No description provided for @vtCheerful.
  ///
  /// In en, this message translates to:
  /// **'Cheerful'**
  String get vtCheerful;

  /// No description provided for @vtCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get vtCalm;

  /// No description provided for @vtNoCharacter.
  ///
  /// In en, this message translates to:
  /// **'Select a character first'**
  String get vtNoCharacter;

  /// No description provided for @hbCharacterHabits.
  ///
  /// In en, this message translates to:
  /// **'Character habits'**
  String get hbCharacterHabits;

  /// No description provided for @hbUserPrefs.
  ///
  /// In en, this message translates to:
  /// **'User preference habits'**
  String get hbUserPrefs;

  /// No description provided for @hbAdd.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get hbAdd;

  /// No description provided for @hbInputHint.
  ///
  /// In en, this message translates to:
  /// **'Habit content'**
  String get hbInputHint;

  /// No description provided for @hbConflict.
  ///
  /// In en, this message translates to:
  /// **'Duplicate entries skipped (lower priority).'**
  String get hbConflict;

  /// No description provided for @hbSyncHint.
  ///
  /// In en, this message translates to:
  /// **'User preferences sync to memory (C3).'**
  String get hbSyncHint;

  /// No description provided for @hbEmpty.
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get hbEmpty;

  /// No description provided for @ulCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get ulCharacters;

  /// No description provided for @ulSpaces.
  ///
  /// In en, this message translates to:
  /// **'Memory spaces'**
  String get ulSpaces;

  /// No description provided for @ulStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get ulStatusLocked;

  /// No description provided for @ulStatusUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get ulStatusUnlocked;

  /// No description provided for @ulStatusEvaluating.
  ///
  /// In en, this message translates to:
  /// **'Evaluating...'**
  String get ulStatusEvaluating;

  /// No description provided for @ulConditionAlwaysLocked.
  ///
  /// In en, this message translates to:
  /// **'Always locked (example)'**
  String get ulConditionAlwaysLocked;

  /// No description provided for @ulConditionAlwaysUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Always unlocked (example)'**
  String get ulConditionAlwaysUnlocked;

  /// No description provided for @ulDemoToggle.
  ///
  /// In en, this message translates to:
  /// **'Demo condition toggle'**
  String get ulDemoToggle;

  /// No description provided for @ulDemoSatisfied.
  ///
  /// In en, this message translates to:
  /// **'Condition satisfied'**
  String get ulDemoSatisfied;

  /// No description provided for @ulDemoUnsatisfied.
  ///
  /// In en, this message translates to:
  /// **'Condition not met'**
  String get ulDemoUnsatisfied;

  /// No description provided for @ulDetail.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get ulDetail;

  /// No description provided for @ulNoPaywallHint.
  ///
  /// In en, this message translates to:
  /// **'The base never implements billing; conditions come from derived apps.'**
  String get ulNoPaywallHint;

  /// No description provided for @ulTargetCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get ulTargetCharacter;

  /// No description provided for @ulTargetSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get ulTargetSpace;

  /// No description provided for @ulMechanism.
  ///
  /// In en, this message translates to:
  /// **'Mechanism only - no purchase'**
  String get ulMechanism;

  /// No description provided for @guideHero.
  ///
  /// In en, this message translates to:
  /// **'Derive your own app from the foundation'**
  String get guideHero;

  /// No description provided for @guideDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery: foundation package + reference app'**
  String get guideDelivery;

  /// No description provided for @guidePortMap.
  ///
  /// In en, this message translates to:
  /// **'Capability to port mapping'**
  String get guidePortMap;

  /// No description provided for @guideStable.
  ///
  /// In en, this message translates to:
  /// **'Stable extension points'**
  String get guideStable;

  /// No description provided for @guideUnstable.
  ///
  /// In en, this message translates to:
  /// **'Do not change'**
  String get guideUnstable;

  /// No description provided for @guideSteps.
  ///
  /// In en, this message translates to:
  /// **'Four steps to derive an app'**
  String get guideSteps;

  /// No description provided for @guideEntry.
  ///
  /// In en, this message translates to:
  /// **'Import foundation.dart as the single entry'**
  String get guideEntry;

  /// No description provided for @guidePersonas.
  ///
  /// In en, this message translates to:
  /// **'Persona examples'**
  String get guidePersonas;

  /// No description provided for @fallbackLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get fallbackLoading;

  /// No description provided for @fallbackEmptyCharacters.
  ///
  /// In en, this message translates to:
  /// **'No characters yet. Create one to start.'**
  String get fallbackEmptyCharacters;

  /// No description provided for @fallbackEmptyMemories.
  ///
  /// In en, this message translates to:
  /// **'No memories yet. Chat a little to build them.'**
  String get fallbackEmptyMemories;

  /// No description provided for @fallbackEmptySpaces.
  ///
  /// In en, this message translates to:
  /// **'No memory spaces yet.'**
  String get fallbackEmptySpaces;

  /// No description provided for @fallbackEmptyMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet.'**
  String get fallbackEmptyMessages;

  /// No description provided for @fallbackErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please retry.'**
  String get fallbackErrorGeneric;

  /// No description provided for @fallbackNetworkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable - using local data.'**
  String get fallbackNetworkUnavailable;

  /// No description provided for @fallbackAdapterLocalFailed.
  ///
  /// In en, this message translates to:
  /// **'The local capability failed. You can still type.'**
  String get fallbackAdapterLocalFailed;

  /// No description provided for @fallbackAdapterRemoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Switched to the local implementation.'**
  String get fallbackAdapterRemoteFailed;

  /// No description provided for @fallbackPermissionMicrophoneDenied.
  ///
  /// In en, this message translates to:
  /// **'Mic access denied. You can still type.'**
  String get fallbackPermissionMicrophoneDenied;

  /// No description provided for @fallbackUnlockLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked. View unlock conditions.'**
  String get fallbackUnlockLocked;

  /// No description provided for @fallbackExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed. Your local data is safe.'**
  String get fallbackExportFailed;

  /// No description provided for @fallbackConfigInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid setting. Reverted to the default.'**
  String get fallbackConfigInvalid;

  /// No description provided for @fallbackNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get fallbackNotFoundTitle;

  /// No description provided for @fallbackNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This route does not exist. Go back to the overview.'**
  String get fallbackNotFoundMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
