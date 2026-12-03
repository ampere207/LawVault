import { canonicalBytes, canonicalize } from './jcs.ts';

/**
 * Signed QR verification tokens (spec §15.3): `base64url(JCS(payload) ‖ Ed25519 signature)`. The payload carries no
 * PII: kind, record id, the first 16 hex digits of the SHA-256 and the signing key id.
 */
export interface QrPayload {
  t: 'ev' | 'dos';
  id: string;
  /** First 16 lowercase hex digits of the registered SHA-256. */
  h: string;
  /** Signing key id (see /public/keys). */
  k: string;
}

export interface QrToken {
  payload: QrPayload;
  /** The exact signed bytes (canonical JSON). */
  signed: Uint8Array;
  signature: Uint8Array;
}

const SIG_LEN = 64;

export function base64urlEncode(bytes: Uint8Array): string {
  let bin = '';
  for (const b of bytes) bin += String.fromCharCode(b);
  return btoa(bin).replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/, '');
}

export function base64urlDecode(text: string): Uint8Array {
  if (!/^[A-Za-z0-9_-]*$/.test(text)) throw new Error('not base64url');
  const b64 = text.replaceAll('-', '+').replaceAll('_', '/') + '==='.slice((text.length + 3) % 4);
  return Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
}

export class QrTokenError extends Error {
  override name = 'QrTokenError';
}

/** The bytes a signer signs for a payload. */
export function qrSigningBytes(payload: QrPayload): Uint8Array {
  return canonicalBytes(payload);
}

export function encodeQrToken(payload: QrPayload, signature: Uint8Array): string {
  if (signature.length !== SIG_LEN) throw new QrTokenError('signature must be 64 bytes');
  const body = qrSigningBytes(payload);
  const out = new Uint8Array(body.length + SIG_LEN);
  out.set(body);
  out.set(signature, body.length);
  return base64urlEncode(out);
}

/** Decodes and validates the shape; does NOT check the signature (see {@link verifyQrToken}). */
export function parseQrToken(raw: string): QrToken {
  let bytes: Uint8Array;
  try {
    bytes = base64urlDecode(raw.trim());
  } catch {
    throw new QrTokenError('token is not base64url');
  }
  if (bytes.length <= SIG_LEN || bytes.length > 1024)
    throw new QrTokenError('token has the wrong length');
  const signed = bytes.slice(0, bytes.length - SIG_LEN);
  const signature = bytes.slice(bytes.length - SIG_LEN);
  let payload: unknown;
  try {
    payload = JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(signed));
  } catch {
    throw new QrTokenError('token payload is not JSON');
  }
  const p = payload as Partial<QrPayload>;
  const ok =
    typeof payload === 'object' &&
    payload !== null &&
    Object.keys(payload).length === 4 &&
    (p.t === 'ev' || p.t === 'dos') &&
    typeof p.id === 'string' &&
    /^[0-9a-f-]{36}$/.test(p.id) &&
    typeof p.h === 'string' &&
    /^[0-9a-f]{16}$/.test(p.h) &&
    typeof p.k === 'string' &&
    /^[0-9a-f]{16}$/.test(p.k);
  if (!ok) throw new QrTokenError('token payload has the wrong shape');
  // Only the canonical encoding is accepted, so one payload has exactly one valid token.
  if (canonicalize(payload) !== new TextDecoder().decode(signed))
    throw new QrTokenError('token is not canonical');
  return { payload: payload as QrPayload, signed, signature };
}

/** Ed25519 signature check with WebCrypto (browsers and Node 20+). */
export async function verifyQrToken(token: QrToken, publicKeyRaw: Uint8Array): Promise<boolean> {
  const key = await crypto.subtle.importKey(
    'raw',
    publicKeyRaw as BufferSource,
    { name: 'Ed25519' },
    false,
    ['verify'],
  );
  return crypto.subtle.verify(
    'Ed25519',
    key,
    token.signature as BufferSource,
    token.signed as BufferSource,
  );
}
