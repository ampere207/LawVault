// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Evidence, sealed at the source.';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navMap => 'Map';

  @override
  String get navQueue => 'Queue';

  @override
  String get navMe => 'Me';

  @override
  String get navCapture => 'Capture evidence';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInEnrollTitle => 'Set up two-step verification';

  @override
  String get signInCredentialsHint =>
      'Use your department account and authenticator app.';

  @override
  String get signInVerifyHint =>
      'Enter the 6-digit code from your authenticator app.';

  @override
  String get signInEnrollHint =>
      'Add this key to your authenticator app, then enter the 6-digit code it shows.';

  @override
  String get signInUsername => 'Username';

  @override
  String get signInUsernameMissing => 'Enter your username';

  @override
  String get signInPassword => 'Password';

  @override
  String get signInPasswordMissing => 'Enter your password';

  @override
  String get signInChecking => 'Checking…';

  @override
  String get signInContinue => 'Continue';

  @override
  String get signInCode => 'Authenticator code';

  @override
  String get signInCodeMissing => 'Enter the 6-digit code';

  @override
  String get signInVerifying => 'Verifying…';

  @override
  String get signInFinishSetup => 'Finish setup';

  @override
  String get signInOtherAccount => 'Use a different account';

  @override
  String get signInKeyCopied => 'Key copied';

  @override
  String get signInCopyKey => 'Copy key';

  @override
  String get captureEyebrow => 'Secure capture';

  @override
  String get captureTitle => 'Capture';

  @override
  String get captureSealed =>
      'Sealed into the encrypted queue on this phone. It uploads when a network is available.';

  @override
  String get captureCameraDenied =>
      'Camera access is off for LawVault. Allow it in your phone’s settings, then try again.';

  @override
  String captureCameraError(String code) {
    return 'The camera could not be opened ($code).';
  }

  @override
  String get captureNoPermissionTitle => 'No permission to capture';

  @override
  String get captureLoadFailedTitle => 'Cases could not be loaded';

  @override
  String get captureLoadingCases => 'Loading cases';

  @override
  String get captureNoCasesTitle => 'No open cases';

  @override
  String get captureNoCasesOffline =>
      'You’re offline and no cases are saved on this phone yet. Connect once to load your open cases; after that you can capture offline.';

  @override
  String get captureNoCasesOnline =>
      'You can capture evidence once you are a member of an open case. Ask your investigator to add you.';

  @override
  String get captureOfflineBanner =>
      'Offline: cases saved on this phone. Captures wait in the queue.';

  @override
  String get captureCaseLabel => 'Case';

  @override
  String get captureTitleLabel => 'Title (optional)';

  @override
  String get capturePhoto => 'Photo';

  @override
  String get captureVideo => 'Video';

  @override
  String get captureSealing => 'Sealing on this phone';

  @override
  String get captureExplainer =>
      'The SHA-256 fingerprint is taken and the file is encrypted on this phone at capture. When the phone is enrolled, the record is signed with its hardware key. The server checks both and registers the item on the ledger when it syncs.';

  @override
  String get queueEyebrow => 'Sync';

  @override
  String get queueTitle => 'Queue';

  @override
  String get queueStateQueued => 'Sealed on this phone · waiting for a network';

  @override
  String get queueStateUploading => 'Uploading';

  @override
  String get queueStateSealing => 'Server checking, encrypting and storing';

  @override
  String get queueStateRegistering => 'Registering on the ledger';

  @override
  String get queueStateRegistered => 'Registered on the ledger';

  @override
  String get queueStateRetrying => 'Will retry automatically';

  @override
  String get queueStateFailed => 'Not registered · needs your attention';

  @override
  String get queueOffline => 'Offline';

  @override
  String get queueSyncing => 'Syncing…';

  @override
  String queueWaiting(int count) {
    return '$count waiting';
  }

  @override
  String queueLastSync(String time) {
    return 'last sync $time';
  }

  @override
  String get queueSyncNow => 'Sync now';

  @override
  String get queueOpening => 'Opening the queue';

  @override
  String get queueLockedTitle => 'Queue could not be opened';

  @override
  String get queueLockedBody =>
      'The encrypted queue on this phone could not be unlocked. Restart the app; if this persists, tell your administrator before reinstalling (captures not yet registered are stored in it).';

  @override
  String get queueEmptyTitle => 'Nothing waiting';

  @override
  String get queueEmptyBody =>
      'Captures appear here, encrypted on this phone, until the server confirms they are registered. They are kept if the app closes or the phone restarts.';

  @override
  String get queueSigned => 'signed on this phone';

  @override
  String get queueUnsigned => 'unsigned';

  @override
  String get queueUploadProgress => 'Upload progress';

  @override
  String get queueRetryNow => 'Retry now';

  @override
  String get meEyebrow => 'Account';

  @override
  String get meTitle => 'Me';

  @override
  String get meProfile => 'Profile';

  @override
  String get meSignedOut => 'Signed out';

  @override
  String get meSignOut => 'Sign out';

  @override
  String get meSignOutHint =>
      'Ends this session. Captures still waiting to upload stay on this phone.';

  @override
  String get meSignedOutOffline =>
      'Signed out on this phone. The server could not be reached, so the session ends when it expires.';

  @override
  String get meThisPhone => 'This phone';

  @override
  String get meAppearance => 'Appearance';

  @override
  String get meDarkTheme => 'Dark theme';

  @override
  String get meThemeDark => 'Midnight Ledger';

  @override
  String get meThemeLight => 'Paper Record (light)';

  @override
  String get meLanguage => 'Language';

  @override
  String get meLanguageDraft => 'Draft · awaiting native-speaker review';

  @override
  String get meLanguageDraftNote =>
      'Hindi and Kannada are draft translations awaiting review by native speakers. The English text is the reference.';

  @override
  String get meOversight => 'Oversight';

  @override
  String get meAlerts => 'Alerts';

  @override
  String get meAlertsHint => 'Integrity, storage and access alerts';

  @override
  String get meReference => 'Reference';

  @override
  String get meLegal => 'Legal quick reference';

  @override
  String get meLegalHint => 'Search BNS, BNSS and BSA sections';

  @override
  String get meDeveloper => 'Developer';

  @override
  String get meGallery => 'Design system gallery';

  @override
  String get meGalleryHint => 'Signature components, both themes';

  @override
  String get meAbout => 'About';

  @override
  String get meScopeNote =>
      'LawVault is an investigation-support system. It can preserve records and surface leads, but it cannot by itself prove that evidence was truthful at collection or guarantee legal admissibility. AI outputs are leads for human review. Legal references are review aids, not legal advice.';

  @override
  String meVersion(String version, String flavor) {
    return 'Version $version · $flavor build';
  }
}
