import { createHash, generateKeyPairSync, sign } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { checkDossierManifest } from './dossier.ts';
import { canonicalize } from './jcs.ts';

const { privateKey, publicKey } = generateKeyPairSync('ed25519');
const raw = new Uint8Array(publicKey.export({ format: 'der', type: 'spki' }).subarray(-32));

const manifest = {
  format: 'lawvault-dossier-manifest/1',
  code: 'LV-DOS-2026-0001',
  pdfSha256: 'a'.repeat(64),
  items: [{ evidenceId: 'x', sha256: 'b'.repeat(64), title: 'Ünïcode é 😀' }],
  warnings: [{ rule: 'R-META-MISSING', severity: 'WARN', evidenceIds: [] }],
};
const bytes = Buffer.from(canonicalize(manifest), 'utf8');
const reg = {
  manifestSha256: createHash('sha256').update(bytes).digest('hex'),
  pdfSha256: 'a'.repeat(64),
  keyId: 'k1',
};
const file = (m: unknown, sig = sign(null, bytes, privateKey).toString('base64url')) =>
  JSON.stringify({ manifest: m, signature: { alg: 'Ed25519', kid: 'k1', value: sig } }, null, 2);

describe('checkDossierManifest', () => {
  it('accepts the genuine manifest, whatever its formatting', async () => {
    const r = await checkDossierManifest(file(manifest), reg, raw);
    expect(r).toMatchObject({
      readable: true,
      manifestHashMatches: true,
      signatureValid: true,
      keyIdMatches: true,
      pdfHashMatches: true,
      itemCount: 1,
      warningCount: 1,
    });
  });

  it('detects an edited manifest (hash and signature both fail)', async () => {
    const r = await checkDossierManifest(file({ ...manifest, warnings: [] }), reg, raw);
    expect(r.manifestHashMatches).toBe(false);
    expect(r.signatureValid).toBe(false);
  });

  it('detects a signature by another key and unreadable input', async () => {
    const other = generateKeyPairSync('ed25519').privateKey;
    const r = await checkDossierManifest(
      file(manifest, sign(null, bytes, other).toString('base64url')),
      reg,
      raw,
    );
    expect(r.manifestHashMatches).toBe(true);
    expect(r.signatureValid).toBe(false);
    expect((await checkDossierManifest('not json', reg, raw)).readable).toBe(false);
    expect((await checkDossierManifest('{"manifest":{}}', reg, raw)).readable).toBe(false);
  });
});
