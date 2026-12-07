import { canonicalBytes } from './jcs.ts';
import { base64urlDecode } from './qr.ts';
import { hashesEqual, sha256Hex } from './sha256.ts';

/** Ed25519 signature check with WebCrypto (browsers and Node 20+). */
export async function verifyEd25519(
  publicKeyRaw: Uint8Array,
  message: Uint8Array,
  signature: Uint8Array,
): Promise<boolean> {
  if (publicKeyRaw.length !== 32 || signature.length !== 64) return false;
  const key = await crypto.subtle.importKey(
    'raw',
    publicKeyRaw as BufferSource,
    { name: 'Ed25519' },
    false,
    ['verify'],
  );
  return crypto.subtle.verify('Ed25519', key, signature as BufferSource, message as BufferSource);
}

/** What the ledger (via the public verify endpoint) says the dossier should be. */
export interface RegisteredDossier {
  manifestSha256: string;
  pdfSha256: string;
  keyId: string;
}

export interface ManifestCheck {
  /** The file parsed as { manifest, signature }. */
  readable: boolean;
  /** SHA-256 of the JCS-canonical manifest equals the registered manifest hash. */
  manifestHashMatches: boolean;
  /** The Ed25519 signature verifies over the JCS-canonical manifest with the given public key. */
  signatureValid: boolean;
  /** The signature names the registered key id. */
  keyIdMatches: boolean;
  /** The manifest's pdfSha256 equals the registered PDF hash. */
  pdfHashMatches: boolean;
  computedSha256: string | null;
  itemCount: number | null;
  warningCount: number | null;
}

const NOT_READABLE: ManifestCheck = {
  readable: false,
  manifestHashMatches: false,
  signatureValid: false,
  keyIdMatches: false,
  pdfHashMatches: false,
  computedSha256: null,
  itemCount: null,
  warningCount: null,
};

/**
 * Checks a dossier-manifest.json (spec §15.2) the way a recipient would: canonicalise the manifest (RFC 8785),
 * hash it, compare with the registered hash, and verify the detached Ed25519 signature. Never throws for bad input.
 */
export async function checkDossierManifest(
  fileText: string,
  registered: RegisteredDossier,
  publicKeyRaw: Uint8Array,
): Promise<ManifestCheck> {
  let file: unknown;
  try {
    file = JSON.parse(fileText);
  } catch {
    return NOT_READABLE;
  }
  const f = file as {
    manifest?: { pdfSha256?: unknown; items?: unknown; warnings?: unknown };
    signature?: { alg?: unknown; kid?: unknown; value?: unknown };
  };
  if (
    typeof f !== 'object' ||
    f === null ||
    typeof f.manifest !== 'object' ||
    f.manifest === null ||
    typeof f.signature !== 'object' ||
    f.signature === null ||
    f.signature.alg !== 'Ed25519' ||
    typeof f.signature.value !== 'string'
  )
    return NOT_READABLE;
  const bytes = canonicalBytes(f.manifest);
  const computed = await sha256Hex(bytes);
  let sig: Uint8Array;
  try {
    sig = base64urlDecode(f.signature.value);
  } catch {
    sig = new Uint8Array();
  }
  return {
    readable: true,
    manifestHashMatches: hashesEqual(computed, registered.manifestSha256),
    signatureValid: await verifyEd25519(publicKeyRaw, bytes, sig).catch(() => false),
    keyIdMatches: f.signature.kid === registered.keyId,
    pdfHashMatches:
      typeof f.manifest.pdfSha256 === 'string' &&
      hashesEqual(f.manifest.pdfSha256, registered.pdfSha256),
    computedSha256: computed,
    itemCount: Array.isArray(f.manifest.items) ? f.manifest.items.length : null,
    warningCount: Array.isArray(f.manifest.warnings) ? f.manifest.warnings.length : null,
  };
}
