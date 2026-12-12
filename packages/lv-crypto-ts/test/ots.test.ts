// Shared OpenTimestamps vectors (packages/contracts/test-vectors/ots.json); the API codec reads the same file.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { describe, expect, it } from 'vitest';
import {
  bitcoinAttestations,
  checkBitcoinAttestation,
  parseOtsFile,
  parseOtsTimestamp,
  pendingCalendars,
} from '../src/index.ts';
import { hex, toHex } from '../src/ots.ts';

const require = createRequire(import.meta.url);
const V = JSON.parse(
  readFileSync(require.resolve('@lawvault/contracts/test-vectors/ots.json'), 'utf8'),
) as {
  digest: string;
  cases: Array<{
    name: string;
    receipt: string;
    otsFile?: string;
    pending: string[];
    bitcoin: Array<{
      height: number;
      msg: string;
      header: string;
      blockHash: string;
      time: string;
      tamperedHeader: string;
    }>;
  }>;
};

describe('OpenTimestamps vectors', () => {
  for (const c of V.cases) {
    it(`${c.name}: attestations as expected`, async () => {
      const t = await parseOtsTimestamp(hex(c.receipt), hex(V.digest));
      expect(pendingCalendars(t)).toEqual(c.pending);
      expect(bitcoinAttestations(t).map((a) => ({ height: a.height, msg: toHex(a.msg) }))).toEqual(
        c.bitcoin.map((b) => ({ height: b.height, msg: b.msg })),
      );
    });
  }

  it('the .ots file parses to the same digest and attestations as the stored receipt', async () => {
    const c = V.cases.find((x) => x.otsFile);
    const f = await parseOtsFile(hex(c?.otsFile ?? ''));
    expect(toHex(f.digest)).toBe(V.digest);
    expect(bitcoinAttestations(f.timestamp).map((a) => a.height)).toEqual([979325]);
  });

  it('the Bitcoin attestation matches the real block header, and the header hashes to its block', async () => {
    for (const b of V.cases.flatMap((c) => c.bitcoin)) {
      const r = await checkBitcoinAttestation(hex(b.msg), b.header);
      expect(r.matches).toBe(true);
      expect(r.blockHash).toBe(b.blockHash);
      expect(r.time.toISOString()).toBe(b.time);
    }
  });

  it('one changed byte in the header is a mismatch', async () => {
    const b = V.cases.flatMap((c) => c.bitcoin)[0];
    if (!b) throw new Error('no bitcoin case');
    const r = await checkBitcoinAttestation(hex(b.msg), b.tamperedHeader);
    expect(r.matches).toBe(false);
    expect(r.blockHash).not.toBe(b.blockHash);
  });

  it('refuses what is not a receipt', async () => {
    await expect(parseOtsFile(new TextEncoder().encode('not an ots file at all'))).rejects.toThrow(
      /not an .ots file/,
    );
    await expect(
      parseOtsTimestamp(hex(V.cases[0]?.receipt.slice(0, 40) ?? ''), hex(V.digest)),
    ).rejects.toThrow(/unexpected end/);
    await expect(checkBitcoinAttestation(hex(V.digest), 'abcd')).rejects.toThrow(/80 bytes/);
  });
});
