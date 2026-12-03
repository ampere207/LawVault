import { ApiError } from '@lawvault/api-client-ts';

// Stable API error codes (RFC 9457 `code`) → plain-language messages (spec §19.8: say what happened and what to do).
const MESSAGES: Record<string, string> = {
  INVALID_CREDENTIALS: 'That username and password don’t match. Check both and try again.',
  ACCOUNT_LOCKED:
    'This account is locked after too many failed attempts. Try again later or ask an administrator.',
  ACCOUNT_INACTIVE: 'This account is suspended. Ask your administrator to reactivate it.',
  RATE_LIMITED: 'Too many attempts. Wait a minute, then try again.',
  MFA_TOKEN_INVALID: 'Your sign-in step expired. Enter your username and password again.',
  MFA_INVALID:
    'That code didn’t match. Check your authenticator app and enter the current 6-digit code.',
  MFA_NOT_ENROLLED:
    'Two-step verification isn’t set up for this account yet. Sign in again to set it up.',
  MFA_ALREADY_ENROLLED:
    'Two-step verification is already set up. Enter the code from your authenticator app.',
  USERNAME_TAKEN: 'That username is already in use. Choose another.',
  VALIDATION_FAILED: 'Some fields are not valid. Check the highlighted fields.',
  CANNOT_DEMOTE_SELF: 'You can’t remove your own admin role or suspend yourself.',
  FORBIDDEN: 'You don’t have permission to do that.',
  NOT_FOUND: 'That record no longer exists. Refresh the page.',
};

export function errorMessage(err: unknown): string {
  if (err instanceof ApiError) {
    const known = MESSAGES[err.code];
    if (known) return known;
    if (err.status >= 500) return 'The server had a problem. Try again in a moment.';
    return err.message || 'The request failed. Try again.';
  }
  if (err instanceof TypeError)
    return 'Can’t reach the server. Check your connection and try again.';
  return 'Something went wrong. Try again.';
}

/** Codes after which the password step must be repeated. */
export function restartsSignIn(err: unknown): boolean {
  return (
    err instanceof ApiError && (err.code === 'MFA_TOKEN_INVALID' || err.code === 'MFA_NOT_ENROLLED')
  );
}
