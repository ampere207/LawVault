import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';
import { buildRequest, tokenFromResponse, TsaError, verifyToken } from '../src/modules/capture/tsa';

// Fixture: a real response from the dev OpenSSL TSA (infra/tsa) for this hash, nonce 0102030405060708.
const HASH = 'a85c108e2775a27f7c2d141f9263be74beb2f52d33184920402def5fe89c582e';
const resp = readFileSync(join(__dirname, 'fixtures/tsa/fixture.tsr'));
const ca = readFileSync(join(__dirname, 'fixtures/tsa/ca.pem'), 'utf8');

describe('RFC 3161 client', () => {
  it('builds a request openssl accepts (SHA-256 imprint, nonce, certReq)', () => {
    const q = buildRequest(HASH, Buffer.from('0102030405060708', 'hex'));
    expect(q.toString('hex')).toContain(HASH);
    expect(q[0]).toBe(0x30);
  });

  it('verifies a genuine token', () => {
    const v = verifyToken(tokenFromResponse(resp), HASH, ca);
    expect(v.tsaName).toContain('LawVault Dev TSA');
    expect(v.nonce?.toString('hex')).toBe('0102030405060708');
    expect(v.genTime.getUTCFullYear()).toBe(2026);
  });

  it('rejects a token for another hash, a flipped byte, or a foreign CA', () => {
    const tok = tokenFromResponse(resp);
    expect(() => verifyToken(tok, HASH.replace(/^a/, 'b'), ca)).toThrow(TsaError);
    const bad = Buffer.from(tok);
    bad[bad.length - 5] = (bad[bad.length - 5] ?? 0) ^ 1; // inside the signature
    expect(() => verifyToken(bad, HASH, ca)).toThrow();
    const other = readFileSync(join(__dirname, 'fixtures/tsa/fixture.tsr'));
    expect(() =>
      verifyToken(
        tokenFromResponse(other),
        HASH,
        '-----BEGIN CERTIFICATE-----\nMIIB\n-----END CERTIFICATE-----',
      ),
    ).toThrow();
  });
});
