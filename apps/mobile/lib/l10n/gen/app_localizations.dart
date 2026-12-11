import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('hi'),
    Locale('kn'),
  ];

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Evidence, sealed at the source.'**
  String get appTagline;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get navQueue;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @navCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture evidence'**
  String get navCapture;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInEnrollTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up two-step verification'**
  String get signInEnrollTitle;

  /// No description provided for @signInCredentialsHint.
  ///
  /// In en, this message translates to:
  /// **'Use your department account and authenticator app.'**
  String get signInCredentialsHint;

  /// No description provided for @signInVerifyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app.'**
  String get signInVerifyHint;

  /// No description provided for @signInEnrollHint.
  ///
  /// In en, this message translates to:
  /// **'Add this key to your authenticator app, then enter the 6-digit code it shows.'**
  String get signInEnrollHint;

  /// No description provided for @signInUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get signInUsername;

  /// No description provided for @signInUsernameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get signInUsernameMissing;

  /// No description provided for @signInPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signInPassword;

  /// No description provided for @signInPasswordMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get signInPasswordMissing;

  /// No description provided for @signInChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get signInChecking;

  /// No description provided for @signInContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get signInContinue;

  /// No description provided for @signInCode.
  ///
  /// In en, this message translates to:
  /// **'Authenticator code'**
  String get signInCode;

  /// No description provided for @signInCodeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get signInCodeMissing;

  /// No description provided for @signInVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get signInVerifying;

  /// No description provided for @signInFinishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get signInFinishSetup;

  /// No description provided for @signInOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use a different account'**
  String get signInOtherAccount;

  /// No description provided for @signInKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Key copied'**
  String get signInKeyCopied;

  /// No description provided for @signInCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get signInCopyKey;

  /// No description provided for @captureEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Secure capture'**
  String get captureEyebrow;

  /// No description provided for @captureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get captureTitle;

  /// No description provided for @captureSealed.
  ///
  /// In en, this message translates to:
  /// **'Sealed into the encrypted queue on this phone. It uploads when a network is available.'**
  String get captureSealed;

  /// No description provided for @captureCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off for LawVault. Allow it in your phone’s settings, then try again.'**
  String get captureCameraDenied;

  /// No description provided for @captureCameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened ({code}).'**
  String captureCameraError(String code);

  /// No description provided for @captureNoPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'No permission to capture'**
  String get captureNoPermissionTitle;

  /// No description provided for @captureLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Cases could not be loaded'**
  String get captureLoadFailedTitle;

  /// No description provided for @captureLoadingCases.
  ///
  /// In en, this message translates to:
  /// **'Loading cases'**
  String get captureLoadingCases;

  /// No description provided for @captureNoCasesTitle.
  ///
  /// In en, this message translates to:
  /// **'No open cases'**
  String get captureNoCasesTitle;

  /// No description provided for @captureNoCasesOffline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline and no cases are saved on this phone yet. Connect once to load your open cases; after that you can capture offline.'**
  String get captureNoCasesOffline;

  /// No description provided for @captureNoCasesOnline.
  ///
  /// In en, this message translates to:
  /// **'You can capture evidence once you are a member of an open case. Ask your investigator to add you.'**
  String get captureNoCasesOnline;

  /// No description provided for @captureOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline: cases saved on this phone. Captures wait in the queue.'**
  String get captureOfflineBanner;

  /// No description provided for @captureCaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get captureCaseLabel;

  /// No description provided for @captureTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get captureTitleLabel;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get capturePhoto;

  /// No description provided for @captureVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get captureVideo;

  /// No description provided for @captureSealing.
  ///
  /// In en, this message translates to:
  /// **'Sealing on this phone'**
  String get captureSealing;

  /// No description provided for @captureExplainer.
  ///
  /// In en, this message translates to:
  /// **'The SHA-256 fingerprint is taken and the file is encrypted on this phone at capture. When the phone is enrolled, the record is signed with its hardware key. The server checks both and registers the item on the ledger when it syncs.'**
  String get captureExplainer;

  /// No description provided for @queueEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get queueEyebrow;

  /// No description provided for @queueTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queueTitle;

  /// No description provided for @queueStateQueued.
  ///
  /// In en, this message translates to:
  /// **'Sealed on this phone · waiting for a network'**
  String get queueStateQueued;

  /// No description provided for @queueStateUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get queueStateUploading;

  /// No description provided for @queueStateSealing.
  ///
  /// In en, this message translates to:
  /// **'Server checking, encrypting and storing'**
  String get queueStateSealing;

  /// No description provided for @queueStateRegistering.
  ///
  /// In en, this message translates to:
  /// **'Registering on the ledger'**
  String get queueStateRegistering;

  /// No description provided for @queueStateRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered on the ledger'**
  String get queueStateRegistered;

  /// No description provided for @queueStateRetrying.
  ///
  /// In en, this message translates to:
  /// **'Will retry automatically'**
  String get queueStateRetrying;

  /// No description provided for @queueStateFailed.
  ///
  /// In en, this message translates to:
  /// **'Not registered · needs your attention'**
  String get queueStateFailed;

  /// No description provided for @queueOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get queueOffline;

  /// No description provided for @queueSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get queueSyncing;

  /// No description provided for @queueWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String queueWaiting(int count);

  /// No description provided for @queueLastSync.
  ///
  /// In en, this message translates to:
  /// **'last sync {time}'**
  String queueLastSync(String time);

  /// No description provided for @queueSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get queueSyncNow;

  /// No description provided for @queueOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening the queue'**
  String get queueOpening;

  /// No description provided for @queueLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue could not be opened'**
  String get queueLockedTitle;

  /// No description provided for @queueLockedBody.
  ///
  /// In en, this message translates to:
  /// **'The encrypted queue on this phone could not be unlocked. Restart the app; if this persists, tell your administrator before reinstalling (captures not yet registered are stored in it).'**
  String get queueLockedBody;

  /// No description provided for @queueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get queueEmptyTitle;

  /// No description provided for @queueEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Captures appear here, encrypted on this phone, until the server confirms they are registered. They are kept if the app closes or the phone restarts.'**
  String get queueEmptyBody;

  /// No description provided for @queueSigned.
  ///
  /// In en, this message translates to:
  /// **'signed on this phone'**
  String get queueSigned;

  /// No description provided for @queueUnsigned.
  ///
  /// In en, this message translates to:
  /// **'unsigned'**
  String get queueUnsigned;

  /// No description provided for @queueUploadProgress.
  ///
  /// In en, this message translates to:
  /// **'Upload progress'**
  String get queueUploadProgress;

  /// No description provided for @queueRetryNow.
  ///
  /// In en, this message translates to:
  /// **'Retry now'**
  String get queueRetryNow;

  /// No description provided for @meEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get meEyebrow;

  /// No description provided for @meTitle.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get meTitle;

  /// No description provided for @meProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get meProfile;

  /// No description provided for @meSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get meSignedOut;

  /// No description provided for @meSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get meSignOut;

  /// No description provided for @meSignOutHint.
  ///
  /// In en, this message translates to:
  /// **'Ends this session. Captures still waiting to upload stay on this phone.'**
  String get meSignOutHint;

  /// No description provided for @meSignedOutOffline.
  ///
  /// In en, this message translates to:
  /// **'Signed out on this phone. The server could not be reached, so the session ends when it expires.'**
  String get meSignedOutOffline;

  /// No description provided for @meThisPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get meThisPhone;

  /// No description provided for @meAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get meAppearance;

  /// No description provided for @meDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get meDarkTheme;

  /// No description provided for @meThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Midnight Ledger'**
  String get meThemeDark;

  /// No description provided for @meThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Paper Record (light)'**
  String get meThemeLight;

  /// No description provided for @meLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get meLanguage;

  /// No description provided for @meLanguageDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft · awaiting native-speaker review'**
  String get meLanguageDraft;

  /// No description provided for @meLanguageDraftNote.
  ///
  /// In en, this message translates to:
  /// **'Hindi and Kannada are draft translations awaiting review by native speakers. The English text is the reference.'**
  String get meLanguageDraftNote;

  /// No description provided for @meOversight.
  ///
  /// In en, this message translates to:
  /// **'Oversight'**
  String get meOversight;

  /// No description provided for @meAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get meAlerts;

  /// No description provided for @meAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'Integrity, storage and access alerts'**
  String get meAlertsHint;

  /// No description provided for @meReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get meReference;

  /// No description provided for @meLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal quick reference'**
  String get meLegal;

  /// No description provided for @meLegalHint.
  ///
  /// In en, this message translates to:
  /// **'Search BNS, BNSS and BSA sections'**
  String get meLegalHint;

  /// No description provided for @meDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get meDeveloper;

  /// No description provided for @meGallery.
  ///
  /// In en, this message translates to:
  /// **'Design system gallery'**
  String get meGallery;

  /// No description provided for @meGalleryHint.
  ///
  /// In en, this message translates to:
  /// **'Signature components, both themes'**
  String get meGalleryHint;

  /// No description provided for @meAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get meAbout;

  /// No description provided for @meScopeNote.
  ///
  /// In en, this message translates to:
  /// **'LawVault is an investigation-support system. It can preserve records and surface leads, but it cannot by itself prove that evidence was truthful at collection or guarantee legal admissibility. AI outputs are leads for human review. Legal references are review aids, not legal advice.'**
  String get meScopeNote;

  /// No description provided for @meVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {flavor} build'**
  String meVersion(String version, String flavor);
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
      <String>['en', 'hi', 'kn'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
