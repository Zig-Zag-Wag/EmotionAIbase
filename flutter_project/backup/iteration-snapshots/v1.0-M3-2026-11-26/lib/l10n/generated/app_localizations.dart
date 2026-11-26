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

  /// Generic count with an ICU placeholder.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s)'**
  String commonItemsCount(Object count);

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
