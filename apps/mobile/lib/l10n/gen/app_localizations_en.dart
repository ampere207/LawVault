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

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get saving => 'Saving…';

  @override
  String get offlineTitle => 'You’re offline';

  @override
  String get fieldEyebrow => 'Field';

  @override
  String get orgPolice => 'Police';

  @override
  String get orgFsl => 'FSL';

  @override
  String get orgCourt => 'Court';

  @override
  String get orgOther => 'another organisation';

  @override
  String get tasksAssigned => 'Assigned to you';

  @override
  String get tasksTransfers => 'Custody transfers';

  @override
  String get tasksLoading => 'Loading tasks';

  @override
  String get tasksLoadFailed => 'Tasks could not be loaded';

  @override
  String get tasksOfflineNoCopy =>
      'Offline, and no saved copy on this phone yet.';

  @override
  String tasksOfflineCopy(String time) {
    return 'Offline: showing the copy saved $time.';
  }

  @override
  String get tasksEmptyTitle => 'No tasks assigned';

  @override
  String get tasksEmptyBody =>
      'Tasks an investigator assigns to you appear here and stay available offline.';

  @override
  String get tasksDone =>
      'Marked done. Captures that named this task are linked.';

  @override
  String get taskStatusOverdue => 'Overdue';

  @override
  String get taskStatusOpen => 'open';

  @override
  String get taskStatusDone => 'done';

  @override
  String get taskStatusCancelled => 'cancelled';

  @override
  String taskDue(String time) {
    return 'due $time';
  }

  @override
  String taskRadius(String meters) {
    return 'within $meters m';
  }

  @override
  String get taskAskCopilot => 'Ask copilot about this case';

  @override
  String get taskMarkDone => 'Mark done';

  @override
  String get transfersLoading => 'Loading transfers';

  @override
  String get transfersNoAccess => 'No access to custody transfers';

  @override
  String get transfersLoadFailed => 'Transfers could not be loaded';

  @override
  String get transfersOfflineBody =>
      'Reconnect to see transfers waiting for you.';

  @override
  String get transfersEmptyTitle => 'Nothing waiting for you';

  @override
  String get transfersEmptyBody => 'Custody transfers sent to you appear here.';

  @override
  String get transferQueued =>
      'Sent. The ledger is busy, so it takes effect once it is recorded.';

  @override
  String get transferAccepted => 'Accepted and recorded on the ledger.';

  @override
  String get transferRejected => 'Rejected and recorded on the ledger.';

  @override
  String transferFrom(String org) {
    return 'Transfer from $org';
  }

  @override
  String get transferCourtAck => 'Court submission to acknowledge';

  @override
  String get transferRecording => 'Recording on ledger…';

  @override
  String get transferAccept => 'Accept';

  @override
  String get transferReject => 'Reject';

  @override
  String get transferCourtOnWeb =>
      'Acknowledge court receipt in the web workspace.';

  @override
  String get transferRejectTitle => 'Reject this transfer';

  @override
  String get transferRejectReason => 'Reason (recorded on the ledger)';

  @override
  String get transferRejectReasonShort =>
      'Give a reason of at least 3 characters.';

  @override
  String get transferRejectConfirm => 'Reject transfer';

  @override
  String get mapEmptyTitle => 'Nothing to show yet';

  @override
  String get mapEmptyBody =>
      'Open tasks assigned to you and your own captures with a location appear here. Missing GPS is shown as missing, never guessed.';

  @override
  String mapOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open tasks',
      one: '1 open task',
    );
    return '$_temp0';
  }

  @override
  String mapPlaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count captures placed',
      one: '1 capture placed',
    );
    return '$_temp0';
  }

  @override
  String mapUnplaced(int count) {
    return '$count without location (not placed)';
  }

  @override
  String get copilotTitle => 'Copilot';

  @override
  String copilotSubtitle(String caseCode) {
    return '$caseCode · read-only, cites this case’s records';
  }

  @override
  String get copilotClose => 'Close copilot';

  @override
  String get copilotAskAbout => 'Ask about this case';

  @override
  String get copilotEmptyBody =>
      'Answers come only from this case’s records and cite them. Suggestions are leads for you to check, not findings.';

  @override
  String get copilotEnglishOnly => 'The copilot reads and answers in English.';

  @override
  String get copilotAsking => 'Asking…';

  @override
  String get copilotAsk => 'Ask';

  @override
  String get copilotStageRetrieving => 'Reading this case’s records…';

  @override
  String get copilotStageGenerating => 'Drafting an answer…';

  @override
  String get copilotStageVerifying =>
      'Checking every sentence against its citations…';

  @override
  String get copilotWorking => 'Working…';

  @override
  String get copilotOffline =>
      'You’re offline. The copilot needs a connection; ask again once you are back online.';

  @override
  String get copilotDenied => 'You don’t have copilot access to this case.';

  @override
  String copilotEngineLocal(String model) {
    return 'Local AI · $model';
  }

  @override
  String copilotEngineExternal(String model) {
    return 'External AI · $model (identifiers redacted)';
  }

  @override
  String get copilotEngineNone => 'No model · extracted from records';

  @override
  String get copilotLegalBanner =>
      'Not legal advice. Section text comes from the ingested corpus; confirm with the public prosecutor or counsel.';

  @override
  String get copilotTruthFact => 'From records';

  @override
  String get copilotTruthInference => 'Inference';

  @override
  String get copilotTruthSuggestion => 'Suggestion';

  @override
  String copilotDropped(int count) {
    return '$count unsupported sentence(s) removed';
  }

  @override
  String get copilotRefMissing =>
      'This reference was not in the records the copilot read.';

  @override
  String get copilotRefOpenWeb =>
      'Open it in the web workspace for the full record.';

  @override
  String copilotCitation(String ref) {
    return 'Citation $ref';
  }

  @override
  String get copilotCreateTaskTitle => 'Create this task?';

  @override
  String copilotCreateTaskAt(String lat, String lon) {
    return 'At $lat, $lon';
  }

  @override
  String copilotCreateTaskFrom(String ref) {
    return '(from $ref)';
  }

  @override
  String get copilotCreateTaskNote =>
      'Suggested by the copilot; you are creating it.';

  @override
  String get copilotCreateTask => 'Create task';

  @override
  String get copilotCreateTaskMore => 'Create task…';

  @override
  String get copilotCreating => 'Creating…';

  @override
  String get copilotTaskCreated => 'Task created';

  @override
  String copilotTaskNeedsPlace(String title) {
    return 'Suggested task: $title. It needs a location; create it from the case map on the web.';
  }

  @override
  String copilotReviewCorrelation(String ref) {
    return 'Review correlation $ref in the web workspace (review queue).';
  }

  @override
  String get alertsLoading => 'Loading alerts';

  @override
  String get alertsOfflineBody =>
      'Alerts need a connection. Pull down to try again.';

  @override
  String get alertsDeniedTitle => 'Alerts go to supervisors and case leads';

  @override
  String get alertsDeniedBody =>
      'Supervisors and system administrators receive these alerts; case leads receive those of their cases.';

  @override
  String get alertsLoadFailed => 'Alerts could not load';

  @override
  String get alertsEmptyTitle => 'No open alerts';

  @override
  String get alertsEmptyBody =>
      'Integrity failures, storage problems, stalled approvals and transfers, ledger mismatches and unusual access patterns appear here.';

  @override
  String get alertAckTitle => 'Acknowledge this alert?';

  @override
  String get alertAckBodyFlag =>
      'This records that you have seen it. It does not review the access flag; that is done on the web.';

  @override
  String get alertAckBody => 'This records that you have seen it.';

  @override
  String get alertAck => 'Acknowledge';

  @override
  String get alertFlagged => 'Flagged for review — why this day stood out';

  @override
  String alertReason(String label, String value, String typical) {
    return '$label: $value (typical up to $typical)';
  }

  @override
  String get alertReviewOnWeb => 'Review on the web.';

  @override
  String get alertServerEnglish =>
      'Alert details come from the server in English.';

  @override
  String get alertSevCritical => 'Critical';

  @override
  String get alertSevHigh => 'High';

  @override
  String get alertSevWarn => 'Warning';

  @override
  String get alertSevInfo => 'Info';

  @override
  String get alertKindInsider => 'Unusual access pattern';

  @override
  String get alertKindDenyBurst => 'Repeated denied requests';

  @override
  String get alertKindMismatch => 'Hash mismatch';

  @override
  String get alertKindMissing => 'Stored copy missing';

  @override
  String get alertKindUnavailable => 'Storage not answering';

  @override
  String get alertKindApproval => 'Approval waiting';

  @override
  String get alertKindTransfer => 'Transfer not accepted';

  @override
  String get alertKindAnchor => 'Public anchor failed';

  @override
  String get alertKindDivergence => 'Ledger and database disagree';

  @override
  String get alertKindMalware => 'Malware scanner flagged an upload';

  @override
  String get legalSearchLabel => 'Words or a citation (e.g. BSA 63)';

  @override
  String get legalQuoteNote =>
      'Quoted from the stored official text. A review aid, not legal advice.';

  @override
  String get legalEnglishText => 'Section text is shown in English, as stored.';

  @override
  String get legalEmptyTitle => 'Search the corpus';

  @override
  String get legalEmptyBody =>
      'Type words describing the facts, or a section number.';

  @override
  String get legalSearching => 'Searching';

  @override
  String get legalFailed => 'Search failed';

  @override
  String get legalOfflineBody => 'Legal search needs a connection.';

  @override
  String get legalNoCorpus => 'No official text loaded yet';

  @override
  String get legalNoMatch => 'No matching section';

  @override
  String get legalNoCorpusBody => 'An administrator loads the Acts first.';

  @override
  String get legalNoMatchBody => 'Try other words.';

  @override
  String legalSource(String source, String version) {
    return 'From $source ($version)';
  }

  @override
  String get deviceChecking => 'Checking this phone…';

  @override
  String get deviceUnavailable => 'Phone status unavailable';

  @override
  String get deviceUnavailableHint => 'Pull to refresh or try again later.';

  @override
  String get deviceEnrol => 'Enrol this phone';

  @override
  String get deviceEnrolHint =>
      'Captures are then signed on this phone. You need a code from your supervisor.';

  @override
  String get deviceOfflineState => 'Enrolled (offline: status not checked)';

  @override
  String get deviceNotFound => 'Enrolment not found on the server';

  @override
  String get deviceRevoked => 'Revoked: captures from this phone are refused';

  @override
  String get deviceActive => 'Enrolled: captures are signed';

  @override
  String get devicePending => 'Enrolled: waiting for the ledger';

  @override
  String deviceReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get deviceTapReenrol => 'Tap to enrol again.';

  @override
  String get deviceLevelStrongbox => 'StrongBox hardware key';

  @override
  String get deviceLevelTee => 'Trusted-environment hardware key';

  @override
  String get deviceLevelEnclave => 'Secure Enclave key';

  @override
  String get deviceLevelSoftware => 'Software key (development only)';

  @override
  String get deviceEnrolledActive =>
      'Phone enrolled. New captures are signed on this phone.';

  @override
  String get deviceEnrolledPending =>
      'Phone enrolled; the ledger will confirm it shortly.';

  @override
  String deviceKeyFailed(String code) {
    return 'This phone could not create a signing key ($code).';
  }

  @override
  String get deviceCodeIntro =>
      'Enter the one-time code from your supervisor. A signing key is created inside this phone’s secure hardware; it never leaves the phone.';

  @override
  String get deviceCodeLabel => 'Code (XXXX-XXXX)';

  @override
  String get deviceEnrolButton => 'Enrol';

  @override
  String get errOffline =>
      'Can’t reach the server. Check your connection and try again.';

  @override
  String get errUnknown => 'Something went wrong. Try again.';

  @override
  String get errServer => 'The server had a problem. Try again in a moment.';

  @override
  String get errForbidden => 'You don’t have permission for this.';

  @override
  String get errFileUnreadable =>
      'The captured file could not be read on this phone.';

  @override
  String get errInvalidCredentials =>
      'That username and password don’t match. Check both and try again.';

  @override
  String get errAccountLocked =>
      'This account is locked after too many failed attempts. Try again later or ask an administrator.';

  @override
  String get errAccountInactive =>
      'This account is suspended. Ask your administrator to reactivate it.';

  @override
  String get errRateLimited =>
      'Too many attempts. Wait a minute, then try again.';

  @override
  String get errMfaTokenInvalid =>
      'Your sign-in step expired. Enter your username and password again.';

  @override
  String get errMfaInvalid =>
      'That code didn’t match. Check your authenticator app and enter the current 6-digit code.';

  @override
  String get errMfaNotEnrolled =>
      'Two-step verification isn’t set up for this account yet. Sign in again to set it up.';

  @override
  String get errMfaAlreadyEnrolled =>
      'Two-step verification is already set up. Enter the code from your authenticator app.';

  @override
  String get errNoRefreshToken =>
      'The server did not return a mobile session. Update the app and try again.';

  @override
  String get errHashMismatch =>
      'The file arrived different from the fingerprint taken on this phone. Nothing was stored. Retry.';

  @override
  String get errSizeMismatch =>
      'The file arrived with a different size. Nothing was stored. Retry.';

  @override
  String get errStorageUnavailable =>
      'Secure storage is unavailable right now. Nothing was stored. Retry shortly.';

  @override
  String get errKeyUnavailable =>
      'The content key could not be released. The stored copy is unaffected. Tell your administrator.';

  @override
  String get errReadbackFailed =>
      'Stored copies could not be verified after writing, so nothing was recorded. Tell your administrator.';

  @override
  String get errCaseClosed =>
      'This case is closed, so evidence cannot be added.';

  @override
  String get errUploadTooLarge => 'This file is larger than the upload limit.';

  @override
  String get errExpired =>
      'The upload took too long and expired. Retry to start again.';

  @override
  String get errDeviceNotTrusted =>
      'This phone is not enrolled for you or was revoked. Ask your supervisor to enrol it again.';

  @override
  String get errSignatureInvalid =>
      'The capture record did not match its signature, so the server refused it. Capture again.';

  @override
  String get errManifestMismatch =>
      'The capture record does not match this case or user. Capture again.';

  @override
  String get errCaptureConflict =>
      'This capture was already sent with different details. Capture again.';

  @override
  String get errNoKey =>
      'This phone’s signing key is missing. Enrol the phone again from Me.';

  @override
  String get errUnauthenticated => 'Sign in again to capture.';

  @override
  String get errStoreFailed => 'The server could not store this capture.';

  @override
  String get errEnrollCodeInvalid =>
      'That code is not valid. Codes are single use and expire; ask for a new one.';

  @override
  String get errKeyInvalid => 'The server did not accept this phone’s key.';

  @override
  String get captureTaskLabel => 'Task (optional)';

  @override
  String get captureNoTask => 'No task';

  @override
  String get captureTaskNeedsEnrolment =>
      'Enrol this phone (Me) to link a capture to one of your tasks.';

  @override
  String get tasksDoneQueued =>
      'Saved on this phone. It will be marked done when there is a network.';

  @override
  String get taskDoneWaiting => 'Done on this phone, waiting to sync';

  @override
  String taskDoneRefused(String reason) {
    return 'Not marked done: $reason';
  }

  @override
  String get dismiss => 'Dismiss';

  @override
  String get errTaskCancelled => 'This task was cancelled.';
}
