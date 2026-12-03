import { Injectable, Logger } from '@nestjs/common';
import {
  createHash,
  createPrivateKey,
  createPublicKey,
  generateKeyPairSync,
  sign,
  verify,
  type KeyObject,
} from 'node:crypto';
import { readFileSync } from 'node:fs';
import { config } from '../../common/config';

export interface QrPayload {
  t: 'ev' | 'dos';
  id: string;
  h: string;
  k: string;
}

const SIG_LEN = 64;
const b64url = (b: Buffer) => b.toString('base64url');

/** JCS for this flat, string-only payload: sorted keys, JSON string escaping (RFC 8785 §3.2.2). */
function canonical(p: QrPayload): Buffer {
  const keys = Object.keys(p).sort() as Array<keyof QrPayload>;
  return Buffer.from(
    `{${keys.map((k) => `${JSON.stringify(k)}:${JSON.stringify(p[k])}`).join(',')}}`,
  );
}

/**
 * Signs and checks QR tokens (spec §15.3) — the same format packages/lv-crypto-ts parses in the verify portal:
 * base64url(JCS(payload) ‖ Ed25519 signature).
 */
@Injectable()
export class QrService {
  private readonly log = new Logger(QrService.name);
  private readonly privateKey: KeyObject;
  private readonly publicKey: KeyObject;
  readonly kid: string;
  readonly publicRaw: Buffer;

  constructor() {
    const c = config();
    if (c.QR_SIGNING_KEY_PATH)
      this.privateKey = createPrivateKey(readFileSync(c.QR_SIGNING_KEY_PATH));
    else {
      if (c.NODE_ENV === 'production')
        throw new Error('QR_SIGNING_KEY_PATH is required in production');
      this.log.warn('QR_SIGNING_KEY_PATH not set: using an ephemeral Ed25519 key (dev/test only)');
      this.privateKey = generateKeyPairSync('ed25519').privateKey;
    }
    this.publicKey = createPublicKey(this.privateKey);
    // Raw key = last 32 bytes of the SPKI DER encoding.
    this.publicRaw = this.publicKey.export({ format: 'der', type: 'spki' }).subarray(-32);
    this.kid = createHash('sha256').update(this.publicRaw).digest('hex').slice(0, 16);
  }

  issue(kind: 'ev' | 'dos', id: string, sha256: string): string {
    const payload: QrPayload = { t: kind, id, h: sha256.slice(0, 16), k: this.kid };
    const body = canonical(payload);
    return b64url(Buffer.concat([body, sign(null, body, this.privateKey)]));
  }

  /** The payload of a genuine, canonical token signed by our key; null otherwise (no detail for outsiders). */
  check(token: string): QrPayload | null {
    if (!/^[A-Za-z0-9_-]+$/.test(token)) return null;
    const bytes = Buffer.from(token, 'base64url');
    if (bytes.length <= SIG_LEN) return null;
    const body = bytes.subarray(0, bytes.length - SIG_LEN);
    const sig = bytes.subarray(bytes.length - SIG_LEN);
    let p: QrPayload;
    try {
      p = JSON.parse(body.toString('utf8')) as QrPayload;
    } catch {
      return null;
    }
    if (typeof p !== 'object' || p === null || Object.keys(p).length !== 4) return null;
    if (p.t !== 'ev' && p.t !== 'dos') return null;
    if (![p.id, p.h, p.k].every((v) => typeof v === 'string')) return null;
    if (p.k !== this.kid || !canonical(p).equals(body)) return null;
    return verify(null, body, this.publicKey, sig) ? p : null;
  }
}
