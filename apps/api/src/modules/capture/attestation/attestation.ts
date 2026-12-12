import { readFileSync } from 'node:fs';
import { createPublicKey, X509Certificate } from 'node:crypto';
import { join } from 'node:path';
import { Problem } from '../../../common/problem';

/**
 * Android Key Attestation chain check (spec §12.1 device enrolment), following Google's guidance at
 * https://developer.android.com/privacy-and-security/security-key-attestation:
 * - the chain (leaf first) must link certificate by certificate and certify the device's signing key;
 * - its last certificate must be, or be signed by, one of Google's published roots (pinned in google-roots.json,
 *   fetched from https://android.googleapis.com/attestation/root);
 * - no certificate may be listed as REVOKED or SUSPENDED in Google's status list (keyed by serial, lowercase hex);
 * - validity periods: Google says to keep trusting chains to the RSA root (serialNumber=f92009e853b6b045)
 *   whatever their validity (old factory keys), so they are checked only for chains to newer roots.
 * Not checked here: the attestation extension itself (challenge, attested security level, boot state).
 */

export type AttestationState = 'ROOT_VERIFIED' | 'UNKNOWN_ROOT' | 'NO_CHAIN';
export type RevocationCheck = 'NOT_LISTED' | 'NOT_CHECKED';

export interface PinnedRoot {
  name: string;
  sha256: string;
  cert: X509Certificate;
  /** Google: chains to this root stay trusted whatever their validity periods. */
  ignoreValidity: boolean;
}

export interface StatusEntry {
  status: string;
  reason?: string;
}
/** Google's attestation status list: serial (lowercase hex, no leading zeros) → entry. null = not available. */
export type StatusList = Record<string, StatusEntry> | null;

export interface AttestationResult {
  state: AttestationState;
  root: string | null;
  revocation: RevocationCheck;
  note: string;
}

const RSA_ROOT_SUBJECT = 'serialNumber=f92009e853b6b045';

export function loadGoogleRoots(file = join(__dirname, 'google-roots.json')): PinnedRoot[] {
  const j = JSON.parse(readFileSync(file, 'utf8')) as {
    roots: Array<{ name: string; sha256: string; pem: string }>;
  };
  return j.roots.map((r) => {
    const cert = new X509Certificate(r.pem);
    if (cert.fingerprint256 !== r.sha256)
      throw new Error(`pinned root ${r.name}: fingerprint mismatch`);
    return {
      name: r.name,
      sha256: r.sha256,
      cert,
      ignoreValidity: cert.subject === RSA_ROOT_SUBJECT,
    };
  });
}

/** Serial as Google keys its status list: the integer in lowercase hex, leading zeros stripped. */
export const statusKey = (c: X509Certificate) => BigInt(`0x${c.serialNumber}`).toString(16);

const invalid = (title: string, detail: string) => new Problem(422, 'KEY_INVALID', title, detail);

export function checkAttestation(
  publicKeyPem: string,
  chainPem: string[],
  roots: PinnedRoot[],
  status: StatusList,
  now = new Date(),
): AttestationResult {
  if (chainPem.length === 0)
    return {
      state: 'NO_CHAIN',
      root: null,
      revocation: 'NOT_CHECKED',
      note: 'No attestation chain was sent; the key is trusted on enrolment only.',
    };
  let certs: X509Certificate[];
  try {
    certs = chainPem.map((pem) => new X509Certificate(pem));
  } catch {
    throw invalid('Attestation chain is not valid', 'A certificate could not be read.');
  }
  const leaf = certs[0];
  const want = createPublicKey(publicKeyPem).export({ type: 'spki', format: 'der' });
  if (!leaf?.publicKey.export({ type: 'spki', format: 'der' }).equals(want))
    throw invalid(
      'Attestation does not match the key',
      'The first attestation certificate is for a different key.',
    );
  for (let i = 0; i + 1 < certs.length; i++) {
    const [c, parent] = [certs[i], certs[i + 1]];
    if (!c || !parent || !c.verify(parent.publicKey))
      throw invalid('Attestation chain is broken', `Certificate ${i} is not signed by ${i + 1}.`);
  }
  const last = certs[certs.length - 1] as X509Certificate;
  const root = roots.find(
    (r) =>
      r.sha256 === last.fingerprint256 ||
      (last.issuer === r.cert.subject && last.verify(r.cert.publicKey)),
  );

  if (status) {
    for (const [i, c] of certs.entries()) {
      const hit = status[statusKey(c)];
      if (hit && (hit.status === 'REVOKED' || hit.status === 'SUSPENDED'))
        throw invalid(
          'Attestation key is revoked',
          `Certificate ${i} is listed by Google as ${hit.status}${hit.reason ? ` (${hit.reason})` : ''}.`,
        );
    }
  }
  const revocation: RevocationCheck = status ? 'NOT_LISTED' : 'NOT_CHECKED';
  const revocationText =
    revocation === 'NOT_LISTED'
      ? 'No certificate is on Google’s revocation list.'
      : 'Google’s revocation list could not be read, so revocation was not checked.';

  if (!root)
    return {
      state: 'UNKNOWN_ROOT',
      root: null,
      revocation,
      note:
        `Chain of ${certs.length} certificates is internally consistent and certifies this key, but it does not ` +
        `end in a pinned Google attestation root. ${revocationText}`,
    };
  if (!root.ignoreValidity) {
    // The leaf of a hardware key carries a fixed 1970–2048 validity by design; the certificates above it must be
    // current (remotely provisioned intermediates live for days to weeks).
    const bad = certs.findIndex(
      (c, i) => i > 0 && (new Date(c.validFrom) > now || new Date(c.validTo) < now),
    );
    if (bad >= 0)
      throw invalid(
        'Attestation chain has expired',
        `Certificate ${bad} is outside its validity period (chains to ${root.name} are checked for validity).`,
      );
  }
  return {
    state: 'ROOT_VERIFIED',
    root: root.name,
    revocation,
    note:
      `Chain of ${certs.length} certificates certifies this key and ends in Google’s ${root.name}. ` +
      `${revocationText} The attestation extension (challenge, attested security level) is not checked.`,
  };
}
