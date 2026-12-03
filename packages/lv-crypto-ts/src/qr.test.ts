import { describe, expect, it } from 'vitest';
import {
  base64urlDecode,
  base64urlEncode,
  encodeQrToken,
  parseQrToken,
  qrSigningBytes,
  verifyQrToken,
  type QrPayload,
} from './qr.ts';

const PAYLOAD: QrPayload = {
  t: 'ev',
  id: '0193a1b2-0000-7000-8000-00000000e001',
  h: '9f2c4e7a1b3d5f60',
  k: '0123456789abcdef',
};

async function keyPair() {
  const kp = (await crypto.subtle.generateKey({ name: 'Ed25519' }, true, [
    'sign',
    'verify',
  ])) as CryptoKeyPair;
  const raw = new Uint8Array(await crypto.subtle.exportKey('raw', kp.publicKey));
  return { kp, raw };
}

describe('QR tokens', () => {
  it('signs, encodes, parses and verifies; any change breaks the signature', async () => {
    const { kp, raw } = await keyPair();
    const sig = new Uint8Array(
      await crypto.subtle.sign('Ed25519', kp.privateKey, qrSigningBytes(PAYLOAD) as BufferSource),
    );
    const token = encodeQrToken(PAYLOAD, sig);
    const parsed = parseQrToken(token);
    expect(parsed.payload).toEqual(PAYLOAD);
    expect(await verifyQrToken(parsed, raw)).toBe(true);

    const forged = encodeQrToken({ ...PAYLOAD, h: '0000000000000000' }, sig);
    expect(await verifyQrToken(parseQrToken(forged), raw)).toBe(false);
    const other = await keyPair();
    expect(await verifyQrToken(parsed, other.raw)).toBe(false);
  });

  it('rejects malformed and non-canonical tokens', () => {
    expect(() => parseQrToken('not a token!')).toThrow(/base64url/);
    expect(() => parseQrToken(base64urlEncode(new Uint8Array(10)))).toThrow(/length/);
    const sig = new Uint8Array(64);
    const spaced = new TextEncoder().encode(JSON.stringify(PAYLOAD, null, 1));
    const bytes = new Uint8Array(spaced.length + 64);
    bytes.set(spaced);
    bytes.set(sig, spaced.length);
    expect(() => parseQrToken(base64urlEncode(bytes))).toThrow(/canonical/);
    const extra = encodeQrToken({ ...PAYLOAD, x: 1 } as unknown as QrPayload, sig);
    expect(() => parseQrToken(extra)).toThrow(/shape/);
  });

  it('round-trips base64url', () => {
    const b = Uint8Array.from({ length: 255 }, (_, i) => i);
    expect(base64urlDecode(base64urlEncode(b))).toEqual(b);
  });
});
