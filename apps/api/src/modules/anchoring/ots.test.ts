import { join } from 'node:path';
import { readFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import {
  OTS_FILE_MAGIC,
  bitcoinHeights,
  otsFile,
  parseTimestamp,
  serializeTimestamp,
  upgradeReceipt,
  type Timestamp,
  type UpgradeResult,
} from './ots';

// A real calendar answer (alice.btc.calendar.opentimestamps.org) for a dev anchor root: public data.
const ROOT = Buffer.from('597fbf2c9471c04d4fa0407622f06b6e7f3f823d0e6567f98ccfc04527bc2d3f', 'hex');
const RECEIPT = Buffer.from(
  'f008d43083b409d6c9a808f0207ad75567c04526f3ce3da098b64326659aa05e63e29a7ab50739d4df90a13fe708f020eddd5c1e38dd2f0a16236d5273e12fd10335f469643bf149d54f7b35e63d87db08f1046b185acff008605c221ac79156530083dfe30d2ef90c8e2e2d68747470733a2f2f616c6963652e6274632e63616c656e6461722e6f70656e74696d657374616d70732e6f7267',
  'hex',
);
const CALENDAR = 'https://alice.btc.calendar.opentimestamps.org';

function pendingNode(t: Timestamp): Timestamp {
  if (t.attestations.some((a) => a.kind === 'pending')) return t;
  for (const o of t.ops) {
    try {
      return pendingNode(o.stamp);
    } catch {
      /* next branch */
    }
  }
  throw new Error('no pending attestation');
}

/** What a calendar sends once Bitcoin has it: sha256, then a block header attestation at `height`. */
function bitcoinAnswer(height: number) {
  const v: number[] = [];
  let n = height;
  do {
    let b = n % 128;
    n = Math.floor(n / 128);
    if (n) b |= 0x80;
    v.push(b);
  } while (n);
  return Buffer.concat([
    Buffer.from([0x08, 0x00]),
    Buffer.from('0588960d73d71901', 'hex'),
    Buffer.from([v.length, ...v]),
  ]);
}

const respond = (status: number, body = Buffer.alloc(0)) =>
  Promise.resolve(new Response(status === 200 ? body : null, { status }));

describe('OpenTimestamps receipts', () => {
  it('parses a real calendar receipt and writes it back byte for byte', () => {
    const t = parseTimestamp(RECEIPT, ROOT);
    expect(serializeTimestamp(t).equals(RECEIPT)).toBe(true);
    const p = pendingNode(t);
    expect(p.attestations).toEqual([{ kind: 'pending', uri: CALENDAR }]);
    expect(bitcoinHeights(t)).toEqual([]);
  });

  it('rejects truncated, trailing and unknown-op receipts', () => {
    expect(() => parseTimestamp(RECEIPT.subarray(0, 40), ROOT)).toThrow(/end of receipt/);
    expect(() => parseTimestamp(Buffer.concat([RECEIPT, Buffer.from([0])]), ROOT)).toThrow(
      /trailing/,
    );
    expect(() => parseTimestamp(Buffer.from([0x55]), ROOT)).toThrow(/unknown op/);
  });

  it('builds a detached .ots file: magic, version 1, sha256, digest, timestamp', () => {
    const f = otsFile(ROOT, RECEIPT);
    expect(f.subarray(0, 31).equals(OTS_FILE_MAGIC)).toBe(true);
    expect([...f.subarray(31, 33)]).toEqual([0x01, 0x08]);
    expect(f.subarray(33, 65).equals(ROOT)).toBe(true);
    expect(f.subarray(65).equals(RECEIPT)).toBe(true);
  });

  it('upgrade asks the calendar for the pending commitment and merges the Bitcoin path', async () => {
    const commitment = pendingNode(parseTimestamp(RECEIPT, ROOT)).msg.toString('hex');
    const asked: string[] = [];
    const r = await upgradeReceipt(ROOT, RECEIPT, (url) => {
      asked.push(String(url));
      return respond(200, bitcoinAnswer(925_000));
    });
    expect(asked).toEqual([`${CALENDAR}/timestamp/${commitment}`]);
    expect(r).toMatchObject({ changed: true, bitcoinHeights: [925_000] });
    // The upgraded receipt still starts from the root, keeps the pending attestation, and is a valid timestamp.
    const t = parseTimestamp(r.receipt, ROOT);
    expect(bitcoinHeights(t)).toEqual([925_000]);
    expect(pendingNode(t).attestations.some((a) => a.kind === 'pending')).toBe(true);
    const leaf = pendingNode(t).ops[0]?.stamp;
    expect(
      leaf?.msg.equals(createHash('sha256').update(Buffer.from(commitment, 'hex')).digest()),
    ).toBe(true);
  });

  it('"not yet" is told apart from an unreachable calendar or a bad answer; none changes the receipt', async () => {
    const cases: Array<[() => Promise<Response>, Partial<UpgradeResult>]> = [
      [() => respond(404), { notYet: [CALENDAR], failed: [] }],
      [
        () => Promise.reject(new TypeError('fetch failed')),
        { notYet: [], failed: [{ uri: CALENDAR, reason: 'UNREACHABLE' }] },
      ],
      [() => respond(503), { notYet: [], failed: [{ uri: CALENDAR, reason: 'HTTP_503' }] }],
      [
        () => respond(200, Buffer.from([0x55, 0x01])),
        { notYet: [], failed: [{ uri: CALENDAR, reason: 'BAD_ANSWER' }] },
      ],
    ];
    for (const [fetchFn, want] of cases) {
      const r = await upgradeReceipt(ROOT, RECEIPT, fetchFn as typeof fetch);
      expect(r).toMatchObject({ changed: false, bitcoinHeights: [], ...want });
      expect(r.receipt.equals(RECEIPT)).toBe(true);
    }
  });

  it('never contacts a calendar that is not https', async () => {
    const plain = Buffer.from(
      RECEIPT.toString('hex').replace('68747470733a2f2f', '687474703a2f2f2f'),
      'hex',
    );
    let calls = 0;
    const r = await upgradeReceipt(ROOT, plain, () => {
      calls++;
      return respond(200, bitcoinAnswer(1));
    });
    expect(calls).toBe(0);
    expect(r).toMatchObject({ changed: false, failed: [{ reason: 'NOT_HTTPS' }] });
  });
});

describe('shared vectors (packages/contracts/test-vectors/ots.json, also read by the browser codec)', () => {
  const V = JSON.parse(
    readFileSync(
      join(__dirname, '../../../../../packages/contracts/test-vectors/ots.json'),
      'utf8',
    ),
  ) as {
    digest: string;
    cases: Array<{ receipt: string; otsFile?: string; bitcoin: Array<{ height: number }> }>;
  };
  const digest = Buffer.from(V.digest, 'hex');
  it.each(V.cases.map((c, i) => [i, c] as const))('case %i parses to the same heights', (_i, c) => {
    const t = parseTimestamp(Buffer.from(c.receipt, 'hex'), digest);
    expect(bitcoinHeights(t)).toEqual(c.bitcoin.map((b) => b.height));
    expect(serializeTimestamp(t).toString('hex')).toBe(c.receipt);
    if (c.otsFile)
      expect(otsFile(digest, Buffer.from(c.receipt, 'hex')).toString('hex')).toBe(c.otsFile);
  });
});
