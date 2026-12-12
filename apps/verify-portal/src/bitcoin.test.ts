// checkOts against the shared vector (packages/contracts/test-vectors/ots.json), with the Bitcoin explorers faked.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { describe, expect, it } from 'vitest';
import { checkOts } from './bitcoin';

const require = createRequire(import.meta.url);
const V = JSON.parse(
  readFileSync(require.resolve('@lawvault/contracts/test-vectors/ots.json'), 'utf8'),
) as {
  digest: string;
  cases: Array<{
    otsFile?: string;
    bitcoin: Array<{ height: number; header: string; blockHash: string; tamperedHeader: string }>;
  }>;
};
const up = V.cases.find((c) => c.otsFile);
const b = up?.bitcoin[0];
if (!up?.otsFile || !b) throw new Error('vector missing');
const bytes = (h: string) => Uint8Array.from(h.match(/../g) ?? [], (x) => parseInt(x, 16));
const FILE = bytes(up.otsFile);

/** An explorer answering from a table; anything else is unreachable. */
const explorer =
  (answers: Record<string, string>, down: string[] = []) =>
  async (url: string) => {
    if (down.some((d) => url.startsWith(d))) throw new TypeError('fetch failed');
    const path = url.replace(/^https:\/\/[^/]+\/api/, '');
    const a = answers[path];
    if (a === undefined) throw new Error('HTTP 404');
    return a;
  };
const good = {
  [`/block-height/${b.height}`]: b.blockHash,
  [`/block/${b.blockHash}/header`]: b.header,
};

describe('OpenTimestamps check in the portal', () => {
  it('a real upgraded receipt is in Bitcoin block 979325', async () => {
    const r = await checkOts(FILE, V.digest, explorer(good));
    expect(r).toMatchObject({ state: 'bitcoin', height: 979325, source: 'blockstream.info' });
  });

  it('falls back to the second explorer when the first is down', async () => {
    const r = await checkOts(FILE, V.digest, explorer(good, ['https://blockstream.info']));
    expect(r).toMatchObject({ state: 'bitcoin', source: 'mempool.space' });
  });

  it('no explorer answering is "unreachable", never a mismatch', async () => {
    const r = await checkOts(
      FILE,
      V.digest,
      explorer(good, ['https://blockstream.info', 'https://mempool.space']),
    );
    expect(r).toEqual({ state: 'unreachable' });
  });

  it('a header that is not the named block, or not the root, is a mismatch', async () => {
    const forged = { ...good, [`/block/${b.blockHash}/header`]: b.tamperedHeader };
    expect((await checkOts(FILE, V.digest, explorer(forged))).state).toBe('mismatch');
  });

  it('a receipt for another root is a mismatch', async () => {
    const r = await checkOts(FILE, 'f'.repeat(64), explorer(good));
    expect(r).toMatchObject({ state: 'mismatch', detail: /different root/ });
  });

  it('a receipt with no Bitcoin attestation yet is calendar-only', async () => {
    const cal = V.cases.find((c) => !c.otsFile && c.bitcoin.length === 0) as unknown as {
      receipt: string;
    };
    const magic = up.otsFile?.slice(0, 2 * (31 + 2 + 32)) ?? '';
    const r = await checkOts(bytes(magic + cal.receipt), V.digest, explorer(good));
    expect(r).toEqual({ state: 'calendar-only' });
  });
});
