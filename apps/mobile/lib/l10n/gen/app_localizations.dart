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

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You’re offline'**
  String get offlineTitle;

  /// No description provided for @fieldEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get fieldEyebrow;

  /// No description provided for @orgPolice.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get orgPolice;

  /// No description provided for @orgFsl.
  ///
  /// In en, this message translates to:
  /// **'FSL'**
  String get orgFsl;

  /// No description provided for @orgCourt.
  ///
  /// In en, this message translates to:
  /// **'Court'**
  String get orgCourt;

  /// No description provided for @orgOther.
  ///
  /// In en, this message translates to:
  /// **'another organisation'**
  String get orgOther;

  /// No description provided for @tasksAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned to you'**
  String get tasksAssigned;

  /// No description provided for @tasksTransfers.
  ///
  /// In en, this message translates to:
  /// **'Custody transfers'**
  String get tasksTransfers;

  /// No description provided for @tasksLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading tasks'**
  String get tasksLoading;

  /// No description provided for @tasksLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Tasks could not be loaded'**
  String get tasksLoadFailed;

  /// No description provided for @tasksOfflineNoCopy.
  ///
  /// In en, this message translates to:
  /// **'Offline, and no saved copy on this phone yet.'**
  String get tasksOfflineNoCopy;

  /// No description provided for @tasksOfflineCopy.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing the copy saved {time}.'**
  String tasksOfflineCopy(String time);

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks assigned'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks an investigator assigns to you appear here and stay available offline.'**
  String get tasksEmptyBody;

  /// No description provided for @tasksDone.
  ///
  /// In en, this message translates to:
  /// **'Marked done. Captures that named this task are linked.'**
  String get tasksDone;

  /// No description provided for @taskStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get taskStatusOverdue;

  /// No description provided for @taskStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get taskStatusOpen;

  /// No description provided for @taskStatusDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get taskStatusDone;

  /// No description provided for @taskStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get taskStatusCancelled;

  /// No description provided for @taskDue.
  ///
  /// In en, this message translates to:
  /// **'due {time}'**
  String taskDue(String time);

  /// No description provided for @taskRadius.
  ///
  /// In en, this message translates to:
  /// **'within {meters} m'**
  String taskRadius(String meters);

  /// No description provided for @taskAskCopilot.
  ///
  /// In en, this message translates to:
  /// **'Ask copilot about this case'**
  String get taskAskCopilot;

  /// No description provided for @taskMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get taskMarkDone;

  /// No description provided for @transfersLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading transfers'**
  String get transfersLoading;

  /// No description provided for @transfersNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No access to custody transfers'**
  String get transfersNoAccess;

  /// No description provided for @transfersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Transfers could not be loaded'**
  String get transfersLoadFailed;

  /// No description provided for @transfersOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Reconnect to see transfers waiting for you.'**
  String get transfersOfflineBody;

  /// No description provided for @transfersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for you'**
  String get transfersEmptyTitle;

  /// No description provided for @transfersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Custody transfers sent to you appear here.'**
  String get transfersEmptyBody;

  /// No description provided for @transferQueued.
  ///
  /// In en, this message translates to:
  /// **'Sent. The ledger is busy, so it takes effect once it is recorded.'**
  String get transferQueued;

  /// No description provided for @transferAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted and recorded on the ledger.'**
  String get transferAccepted;

  /// No description provided for @transferRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected and recorded on the ledger.'**
  String get transferRejected;

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'Transfer from {org}'**
  String transferFrom(String org);

  /// No description provided for @transferCourtAck.
  ///
  /// In en, this message translates to:
  /// **'Court submission to acknowledge'**
  String get transferCourtAck;

  /// No description provided for @transferRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording on ledger…'**
  String get transferRecording;

  /// No description provided for @transferAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get transferAccept;

  /// No description provided for @transferReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get transferReject;

  /// No description provided for @transferCourtOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge court receipt in the web workspace.'**
  String get transferCourtOnWeb;

  /// No description provided for @transferRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this transfer'**
  String get transferRejectTitle;

  /// No description provided for @transferRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (recorded on the ledger)'**
  String get transferRejectReason;

  /// No description provided for @transferRejectReasonShort.
  ///
  /// In en, this message translates to:
  /// **'Give a reason of at least 3 characters.'**
  String get transferRejectReasonShort;

  /// No description provided for @transferRejectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reject transfer'**
  String get transferRejectConfirm;

  /// No description provided for @mapEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get mapEmptyTitle;

  /// No description provided for @mapEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Open tasks assigned to you and your own captures with a location appear here. Missing GPS is shown as missing, never guessed.'**
  String get mapEmptyBody;

  /// No description provided for @mapOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open task} other{{count} open tasks}}'**
  String mapOpenTasks(int count);

  /// No description provided for @mapPlaced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 capture placed} other{{count} captures placed}}'**
  String mapPlaced(int count);

  /// No description provided for @mapUnplaced.
  ///
  /// In en, this message translates to:
  /// **'{count} without location (not placed)'**
  String mapUnplaced(int count);

  /// No description provided for @copilotTitle.
  ///
  /// In en, this message translates to:
  /// **'Copilot'**
  String get copilotTitle;

  /// No description provided for @copilotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{caseCode} · read-only, cites this case’s records'**
  String copilotSubtitle(String caseCode);

  /// No description provided for @copilotClose.
  ///
  /// In en, this message translates to:
  /// **'Close copilot'**
  String get copilotClose;

  /// No description provided for @copilotAskAbout.
  ///
  /// In en, this message translates to:
  /// **'Ask about this case'**
  String get copilotAskAbout;

  /// No description provided for @copilotEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Answers come only from this case’s records and cite them. Suggestions are leads for you to check, not findings.'**
  String get copilotEmptyBody;

  /// No description provided for @copilotEnglishOnly.
  ///
  /// In en, this message translates to:
  /// **'The copilot reads and answers in English.'**
  String get copilotEnglishOnly;

  /// No description provided for @copilotAsking.
  ///
  /// In en, this message translates to:
  /// **'Asking…'**
  String get copilotAsking;

  /// No description provided for @copilotAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get copilotAsk;

  /// No description provided for @copilotStageRetrieving.
  ///
  /// In en, this message translates to:
  /// **'Reading this case’s records…'**
  String get copilotStageRetrieving;

  /// No description provided for @copilotStageGenerating.
  ///
  /// In en, this message translates to:
  /// **'Drafting an answer…'**
  String get copilotStageGenerating;

  /// No description provided for @copilotStageVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking every sentence against its citations…'**
  String get copilotStageVerifying;

  /// No description provided for @copilotWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get copilotWorking;

  /// No description provided for @copilotOffline.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. The copilot needs a connection; ask again once you are back online.'**
  String get copilotOffline;

  /// No description provided for @copilotDenied.
  ///
  /// In en, this message translates to:
  /// **'You don’t have copilot access to this case.'**
  String get copilotDenied;

  /// No description provided for @copilotEngineLocal.
  ///
  /// In en, this message translates to:
  /// **'Local AI · {model}'**
  String copilotEngineLocal(String model);

  /// No description provided for @copilotEngineExternal.
  ///
  /// In en, this message translates to:
  /// **'External AI · {model} (identifiers redacted)'**
  String copilotEngineExternal(String model);

  /// No description provided for @copilotEngineNone.
  ///
  /// In en, this message translates to:
  /// **'No model · extracted from records'**
  String get copilotEngineNone;

  /// No description provided for @copilotLegalBanner.
  ///
  /// In en, this message translates to:
  /// **'Not legal advice. Section text comes from the ingested corpus; confirm with the public prosecutor or counsel.'**
  String get copilotLegalBanner;

  /// No description provided for @copilotTruthFact.
  ///
  /// In en, this message translates to:
  /// **'From records'**
  String get copilotTruthFact;

  /// No description provided for @copilotTruthInference.
  ///
  /// In en, this message translates to:
  /// **'Inference'**
  String get copilotTruthInference;

  /// No description provided for @copilotTruthSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get copilotTruthSuggestion;

  /// No description provided for @copilotDropped.
  ///
  /// In en, this message translates to:
  /// **'{count} unsupported sentence(s) removed'**
  String copilotDropped(int count);

  /// No description provided for @copilotRefMissing.
  ///
  /// In en, this message translates to:
  /// **'This reference was not in the records the copilot read.'**
  String get copilotRefMissing;

  /// No description provided for @copilotRefOpenWeb.
  ///
  /// In en, this message translates to:
  /// **'Open it in the web workspace for the full record.'**
  String get copilotRefOpenWeb;

  /// No description provided for @copilotCitation.
  ///
  /// In en, this message translates to:
  /// **'Citation {ref}'**
  String copilotCitation(String ref);

  /// No description provided for @copilotCreateTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Create this task?'**
  String get copilotCreateTaskTitle;

  /// No description provided for @copilotCreateTaskAt.
  ///
  /// In en, this message translates to:
  /// **'At {lat}, {lon}'**
  String copilotCreateTaskAt(String lat, String lon);

  /// No description provided for @copilotCreateTaskFrom.
  ///
  /// In en, this message translates to:
  /// **'(from {ref})'**
  String copilotCreateTaskFrom(String ref);

  /// No description provided for @copilotCreateTaskNote.
  ///
  /// In en, this message translates to:
  /// **'Suggested by the copilot; you are creating it.'**
  String get copilotCreateTaskNote;

  /// No description provided for @copilotCreateTask.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get copilotCreateTask;

  /// No description provided for @copilotCreateTaskMore.
  ///
  /// In en, this message translates to:
  /// **'Create task…'**
  String get copilotCreateTaskMore;

  /// No description provided for @copilotCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get copilotCreating;

  /// No description provided for @copilotTaskCreated.
  ///
  /// In en, this message translates to:
  /// **'Task created'**
  String get copilotTaskCreated;

  /// No description provided for @copilotTaskNeedsPlace.
  ///
  /// In en, this message translates to:
  /// **'Suggested task: {title}. It needs a location; create it from the case map on the web.'**
  String copilotTaskNeedsPlace(String title);

  /// No description provided for @copilotReviewCorrelation.
  ///
  /// In en, this message translates to:
  /// **'Review correlation {ref} in the web workspace (review queue).'**
  String copilotReviewCorrelation(String ref);

  /// No description provided for @alertsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading alerts'**
  String get alertsLoading;

  /// No description provided for @alertsOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Alerts need a connection. Pull down to try again.'**
  String get alertsOfflineBody;

  /// No description provided for @alertsDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts go to supervisors and case leads'**
  String get alertsDeniedTitle;

  /// No description provided for @alertsDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Supervisors and system administrators receive these alerts; case leads receive those of their cases.'**
  String get alertsDeniedBody;

  /// No description provided for @alertsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Alerts could not load'**
  String get alertsLoadFailed;

  /// No description provided for @alertsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No open alerts'**
  String get alertsEmptyTitle;

  /// No description provided for @alertsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Integrity failures, storage problems, stalled approvals and transfers, ledger mismatches and unusual access patterns appear here.'**
  String get alertsEmptyBody;

  /// No description provided for @alertAckTitle.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge this alert?'**
  String get alertAckTitle;

  /// No description provided for @alertAckBodyFlag.
  ///
  /// In en, this message translates to:
  /// **'This records that you have seen it. It does not review the access flag; that is done on the web.'**
  String get alertAckBodyFlag;

  /// No description provided for @alertAckBody.
  ///
  /// In en, this message translates to:
  /// **'This records that you have seen it.'**
  String get alertAckBody;

  /// No description provided for @alertAck.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get alertAck;

  /// No description provided for @alertFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged for review — why this day stood out'**
  String get alertFlagged;

  /// No description provided for @alertReason.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value} (typical up to {typical})'**
  String alertReason(String label, String value, String typical);

  /// No description provided for @alertReviewOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Review on the web.'**
  String get alertReviewOnWeb;

  /// No description provided for @alertServerEnglish.
  ///
  /// In en, this message translates to:
  /// **'Alert details come from the server in English.'**
  String get alertServerEnglish;

  /// No description provided for @alertSevCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get alertSevCritical;

  /// No description provided for @alertSevHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get alertSevHigh;

  /// No description provided for @alertSevWarn.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get alertSevWarn;

  /// No description provided for @alertSevInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get alertSevInfo;

  /// No description provided for @alertKindInsider.
  ///
  /// In en, this message translates to:
  /// **'Unusual access pattern'**
  String get alertKindInsider;

  /// No description provided for @alertKindDenyBurst.
  ///
  /// In en, this message translates to:
  /// **'Repeated denied requests'**
  String get alertKindDenyBurst;

  /// No description provided for @alertKindMismatch.
  ///
  /// In en, this message translates to:
  /// **'Hash mismatch'**
  String get alertKindMismatch;

  /// No description provided for @alertKindMissing.
  ///
  /// In en, this message translates to:
  /// **'Stored copy missing'**
  String get alertKindMissing;

  /// No description provided for @alertKindUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Storage not answering'**
  String get alertKindUnavailable;

  /// No description provided for @alertKindApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval waiting'**
  String get alertKindApproval;

  /// No description provided for @alertKindTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer not accepted'**
  String get alertKindTransfer;

  /// No description provided for @alertKindAnchor.
  ///
  /// In en, this message translates to:
  /// **'Public anchor failed'**
  String get alertKindAnchor;

  /// No description provided for @alertKindDivergence.
  ///
  /// In en, this message translates to:
  /// **'Ledger and database disagree'**
  String get alertKindDivergence;

  /// No description provided for @alertKindMalware.
  ///
  /// In en, this message translates to:
  /// **'Malware scanner flagged an upload'**
  String get alertKindMalware;

  /// No description provided for @legalSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Words or a citation (e.g. BSA 63)'**
  String get legalSearchLabel;

  /// No description provided for @legalQuoteNote.
  ///
  /// In en, this message translates to:
  /// **'Quoted from the stored official text. A review aid, not legal advice.'**
  String get legalQuoteNote;

  /// No description provided for @legalEnglishText.
  ///
  /// In en, this message translates to:
  /// **'Section text is shown in English, as stored.'**
  String get legalEnglishText;

  /// No description provided for @legalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Search the corpus'**
  String get legalEmptyTitle;

  /// No description provided for @legalEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Type words describing the facts, or a section number.'**
  String get legalEmptyBody;

  /// No description provided for @legalSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get legalSearching;

  /// No description provided for @legalFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed'**
  String get legalFailed;

  /// No description provided for @legalOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Legal search needs a connection.'**
  String get legalOfflineBody;

  /// No description provided for @legalNoCorpus.
  ///
  /// In en, this message translates to:
  /// **'No official text loaded yet'**
  String get legalNoCorpus;

  /// No description provided for @legalNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching section'**
  String get legalNoMatch;

  /// No description provided for @legalNoCorpusBody.
  ///
  /// In en, this message translates to:
  /// **'An administrator loads the Acts first.'**
  String get legalNoCorpusBody;

  /// No description provided for @legalNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try other words.'**
  String get legalNoMatchBody;

  /// No description provided for @legalSource.
  ///
  /// In en, this message translates to:
  /// **'From {source} ({version})'**
  String legalSource(String source, String version);

  /// No description provided for @deviceChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking this phone…'**
  String get deviceChecking;

  /// No description provided for @deviceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Phone status unavailable'**
  String get deviceUnavailable;

  /// No description provided for @deviceUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh or try again later.'**
  String get deviceUnavailableHint;

  /// No description provided for @deviceEnrol.
  ///
  /// In en, this message translates to:
  /// **'Enrol this phone'**
  String get deviceEnrol;

  /// No description provided for @deviceEnrolHint.
  ///
  /// In en, this message translates to:
  /// **'Captures are then signed on this phone. You need a code from your supervisor.'**
  String get deviceEnrolHint;

  /// No description provided for @deviceOfflineState.
  ///
  /// In en, this message translates to:
  /// **'Enrolled (offline: status not checked)'**
  String get deviceOfflineState;

  /// No description provided for @deviceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Enrolment not found on the server'**
  String get deviceNotFound;

  /// No description provided for @deviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked: captures from this phone are refused'**
  String get deviceRevoked;

  /// No description provided for @deviceActive.
  ///
  /// In en, this message translates to:
  /// **'Enrolled: captures are signed'**
  String get deviceActive;

  /// No description provided for @devicePending.
  ///
  /// In en, this message translates to:
  /// **'Enrolled: waiting for the ledger'**
  String get devicePending;

  /// No description provided for @deviceReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String deviceReason(String reason);

  /// No description provided for @deviceTapReenrol.
  ///
  /// In en, this message translates to:
  /// **'Tap to enrol again.'**
  String get deviceTapReenrol;

  /// No description provided for @deviceLevelStrongbox.
  ///
  /// In en, this message translates to:
  /// **'StrongBox hardware key'**
  String get deviceLevelStrongbox;

  /// No description provided for @deviceLevelTee.
  ///
  /// In en, this message translates to:
  /// **'Trusted-environment hardware key'**
  String get deviceLevelTee;

  /// No description provided for @deviceLevelEnclave.
  ///
  /// In en, this message translates to:
  /// **'Secure Enclave key'**
  String get deviceLevelEnclave;

  /// No description provided for @deviceLevelSoftware.
  ///
  /// In en, this message translates to:
  /// **'Software key (development only)'**
  String get deviceLevelSoftware;

  /// No description provided for @deviceEnrolledActive.
  ///
  /// In en, this message translates to:
  /// **'Phone enrolled. New captures are signed on this phone.'**
  String get deviceEnrolledActive;

  /// No description provided for @deviceEnrolledPending.
  ///
  /// In en, this message translates to:
  /// **'Phone enrolled; the ledger will confirm it shortly.'**
  String get deviceEnrolledPending;

  /// No description provided for @deviceKeyFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone could not create a signing key ({code}).'**
  String deviceKeyFailed(String code);

  /// No description provided for @deviceCodeIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the one-time code from your supervisor. A signing key is created inside this phone’s secure hardware; it never leaves the phone.'**
  String get deviceCodeIntro;

  /// No description provided for @deviceCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code (XXXX-XXXX)'**
  String get deviceCodeLabel;

  /// No description provided for @deviceEnrolButton.
  ///
  /// In en, this message translates to:
  /// **'Enrol'**
  String get deviceEnrolButton;

  /// No description provided for @errOffline.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach the server. Check your connection and try again.'**
  String get errOffline;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errUnknown;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again in a moment.'**
  String get errServer;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don’t have permission for this.'**
  String get errForbidden;

  /// No description provided for @errFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The captured file could not be read on this phone.'**
  String get errFileUnreadable;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'That username and password don’t match. Check both and try again.'**
  String get errInvalidCredentials;

  /// No description provided for @errAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'This account is locked after too many failed attempts. Try again later or ask an administrator.'**
  String get errAccountLocked;

  /// No description provided for @errAccountInactive.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended. Ask your administrator to reactivate it.'**
  String get errAccountInactive;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute, then try again.'**
  String get errRateLimited;

  /// No description provided for @errMfaTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in step expired. Enter your username and password again.'**
  String get errMfaTokenInvalid;

  /// No description provided for @errMfaInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code didn’t match. Check your authenticator app and enter the current 6-digit code.'**
  String get errMfaInvalid;

  /// No description provided for @errMfaNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification isn’t set up for this account yet. Sign in again to set it up.'**
  String get errMfaNotEnrolled;

  /// No description provided for @errMfaAlreadyEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification is already set up. Enter the code from your authenticator app.'**
  String get errMfaAlreadyEnrolled;

  /// No description provided for @errNoRefreshToken.
  ///
  /// In en, this message translates to:
  /// **'The server did not return a mobile session. Update the app and try again.'**
  String get errNoRefreshToken;

  /// No description provided for @errHashMismatch.
  ///
  /// In en, this message translates to:
  /// **'The file arrived different from the fingerprint taken on this phone. Nothing was stored. Retry.'**
  String get errHashMismatch;

  /// No description provided for @errSizeMismatch.
  ///
  /// In en, this message translates to:
  /// **'The file arrived with a different size. Nothing was stored. Retry.'**
  String get errSizeMismatch;

  /// No description provided for @errStorageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Secure storage is unavailable right now. Nothing was stored. Retry shortly.'**
  String get errStorageUnavailable;

  /// No description provided for @errKeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The content key could not be released. The stored copy is unaffected. Tell your administrator.'**
  String get errKeyUnavailable;

  /// No description provided for @errReadbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Stored copies could not be verified after writing, so nothing was recorded. Tell your administrator.'**
  String get errReadbackFailed;

  /// No description provided for @errCaseClosed.
  ///
  /// In en, this message translates to:
  /// **'This case is closed, so evidence cannot be added.'**
  String get errCaseClosed;

  /// No description provided for @errUploadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than the upload limit.'**
  String get errUploadTooLarge;

  /// No description provided for @errExpired.
  ///
  /// In en, this message translates to:
  /// **'The upload took too long and expired. Retry to start again.'**
  String get errExpired;

  /// No description provided for @errDeviceNotTrusted.
  ///
  /// In en, this message translates to:
  /// **'This phone is not enrolled for you or was revoked. Ask your supervisor to enrol it again.'**
  String get errDeviceNotTrusted;

  /// No description provided for @errSignatureInvalid.
  ///
  /// In en, this message translates to:
  /// **'The capture record did not match its signature, so the server refused it. Capture again.'**
  String get errSignatureInvalid;

  /// No description provided for @errManifestMismatch.
  ///
  /// In en, this message translates to:
  /// **'The capture record does not match this case or user. Capture again.'**
  String get errManifestMismatch;

  /// No description provided for @errCaptureConflict.
  ///
  /// In en, this message translates to:
  /// **'This capture was already sent with different details. Capture again.'**
  String get errCaptureConflict;

  /// No description provided for @errNoKey.
  ///
  /// In en, this message translates to:
  /// **'This phone’s signing key is missing. Enrol the phone again from Me.'**
  String get errNoKey;

  /// No description provided for @errUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to capture.'**
  String get errUnauthenticated;

  /// No description provided for @errStoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The server could not store this capture.'**
  String get errStoreFailed;

  /// No description provided for @errEnrollCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid. Codes are single use and expire; ask for a new one.'**
  String get errEnrollCodeInvalid;

  /// No description provided for @errKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this phone’s key.'**
  String get errKeyInvalid;

  /// No description provided for @captureTaskLabel.
  ///
  /// In en, this message translates to:
  /// **'Task (optional)'**
  String get captureTaskLabel;

  /// No description provided for @captureNoTask.
  ///
  /// In en, this message translates to:
  /// **'No task'**
  String get captureNoTask;

  /// No description provided for @captureTaskNeedsEnrolment.
  ///
  /// In en, this message translates to:
  /// **'Enrol this phone (Me) to link a capture to one of your tasks.'**
  String get captureTaskNeedsEnrolment;

  /// No description provided for @tasksDoneQueued.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will be marked done when there is a network.'**
  String get tasksDoneQueued;

  /// No description provided for @taskDoneWaiting.
  ///
  /// In en, this message translates to:
  /// **'Done on this phone, waiting to sync'**
  String get taskDoneWaiting;

  /// No description provided for @taskDoneRefused.
  ///
  /// In en, this message translates to:
  /// **'Not marked done: {reason}'**
  String taskDoneRefused(String reason);

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @errTaskCancelled.
  ///
  /// In en, this message translates to:
  /// **'This task was cancelled.'**
  String get errTaskCancelled;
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
