import 'package:lawvault_mobile/l10n/gen/app_localizations.dart';

/// Localised text for a failure's stable code (AuthFailure, CaptureFailure, queued sync errors; spec §19.8).
/// The data layer has no BuildContext, so it keeps an English message; that message is the fallback for a code
/// without a translation (for example a server-provided copilot error), in every language.
String failureText(AppLocalizations t, String? code, String fallback) {
  final c = code ?? '';
  final text = switch (c) {
    'OFFLINE' => t.errOffline,
    'UNKNOWN' => t.errUnknown,
    'FORBIDDEN' || 'HTTP_403' => t.errForbidden,
    'FILE_UNREADABLE' => t.errFileUnreadable,
    'INVALID_CREDENTIALS' => t.errInvalidCredentials,
    'ACCOUNT_LOCKED' => t.errAccountLocked,
    'ACCOUNT_INACTIVE' => t.errAccountInactive,
    'RATE_LIMITED' => t.errRateLimited,
    'MFA_TOKEN_INVALID' => t.errMfaTokenInvalid,
    'MFA_INVALID' => t.errMfaInvalid,
    'MFA_NOT_ENROLLED' => t.errMfaNotEnrolled,
    'MFA_ALREADY_ENROLLED' => t.errMfaAlreadyEnrolled,
    'NO_REFRESH_TOKEN' => t.errNoRefreshToken,
    'HASH_MISMATCH' => t.errHashMismatch,
    'SIZE_MISMATCH' => t.errSizeMismatch,
    'STORAGE_UNAVAILABLE' => t.errStorageUnavailable,
    'KEY_UNAVAILABLE' => t.errKeyUnavailable,
    'READBACK_FAILED' => t.errReadbackFailed,
    'CASE_CLOSED' => t.errCaseClosed,
    'UPLOAD_TOO_LARGE' => t.errUploadTooLarge,
    'EXPIRED' || 'UPLOAD_EXPIRED' => t.errExpired,
    'DEVICE_NOT_TRUSTED' => t.errDeviceNotTrusted,
    'SIGNATURE_INVALID' => t.errSignatureInvalid,
    'MANIFEST_MISMATCH' => t.errManifestMismatch,
    'CAPTURE_CONFLICT' => t.errCaptureConflict,
    'NO_KEY' => t.errNoKey,
    'UNAUTHENTICATED' => t.errUnauthenticated,
    'FAILED' => t.errStoreFailed,
    'ENROLL_CODE_INVALID' => t.errEnrollCodeInvalid,
    'KEY_INVALID' => t.errKeyInvalid,
    'TASK_CANCELLED' => t.errTaskCancelled,
    _ when c.startsWith('HTTP_5') => t.errServer,
    _ => null,
  };
  return text ?? fallback;
}
