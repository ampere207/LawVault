// Shared test vectors (packages/contracts/test-vectors). Every implementation must pass these unchanged.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { describe, expect, it } from 'vitest';
import { canonicalize, sha256Hex, hashesEqual, verifyMerkleProof } from '../src/index.ts';

const require = createRequire(import.meta.url);
const load = (name: string) =>
  JSON.parse(readFileSync(require.resolve(`@lawvault/contracts/test-vectors/${name}`), 'utf8'));

type ShaInput =
  | { type: 'utf8'; value: string }
  | { type: 'repeat'; value: string; count: number }
  | { type: 'pattern'; length: number; modulus: number };

function materialise(input: ShaInput): Uint8Array {
  switch (input.type) {
    case 'utf8':
      return new TextEncoder().encode(input.value);
    case 'repeat':
      return new TextEncoder().encode(input.value.repeat(input.count));
    case 'pattern': {
      const out = new Uint8Array(input.length);
      for (let i = 0; i < input.length; i++) out[i] = i % input.modulus;
      return out;
    }
  }
}

/** Splits bytes into an irregular-sized stream to prove chunk boundaries don't matter. */
function asStream(bytes: Uint8Array): ReadableStream<Uint8Array> {
  const sizes = [1, 7, 65_536, 1_000_003, 4 * 1024 * 1024];
  let off = 0;
  let i = 0;
  return new ReadableStream({
    pull(ctrl) {
      if (off >= bytes.byteLength) return ctrl.close();
      const n = sizes[i++ % sizes.length] ?? 1;
      ctrl.enqueue(bytes.subarray(off, off + n));
      off += n;
    },
  });
}

const sha = load('sha256.json') as {
  cases: Array<{ id: string; input: ShaInput; sizeBytes: number; sha256: string }>;
};
const jcs = load('jcs.json') as {
  cases: Array<{ id: string; input: string; canonical: string; canonicalSha256: string }>;
};

describe('sha256 vectors', () => {
  it.each(sha.cases)('$id (Uint8Array)', async (c) => {
    const bytes = materialise(c.input);
    expect(bytes.byteLength).toBe(c.sizeBytes);
    expect(await sha256Hex(bytes)).toBe(c.sha256);
  });

  it.each(sha.cases)('$id (irregular stream)', async (c) => {
    expect(await sha256Hex(asStream(materialise(c.input)))).toBe(c.sha256);
  });

  it('reports progress up to the full size', async () => {
    const c = sha.cases.find((x) => x.id === 'pattern-multichunk');
    if (!c) throw new Error('vector pattern-multichunk missing');
    let last = 0;
    await sha256Hex(materialise(c.input), { onProgress: (n) => (last = n) });
    expect(last).toBe(c.sizeBytes);
  });

  it('can be aborted', async () => {
    const ctrl = new AbortController();
    ctrl.abort();
    await expect(sha256Hex(new Uint8Array(10), { signal: ctrl.signal })).rejects.toThrow();
  });
});

describe('jcs vectors (cross-checks python rfc8785 output)', () => {
  it.each(jcs.cases)('$id', async (c) => {
    const out = canonicalize(JSON.parse(c.input));
    expect(out).toBe(c.canonical);
    expect(await sha256Hex(new TextEncoder().encode(out))).toBe(c.canonicalSha256);
  });

  it('rejects non-finite numbers', () => {
    expect(() => canonicalize(Number.NaN)).toThrow();
  });
});

describe('hashesEqual', () => {
  it('is case-insensitive and length-checked', () => {
    expect(hashesEqual('ABCDEF', 'abcdef')).toBe(true);
    expect(hashesEqual('abc', 'abcd')).toBe(false);
    expect(hashesEqual('abc', 'abd')).toBe(false);
  });
});

describe('merkle vectors', () => {
  const v = load('merkle.json') as {
    cases: Array<{
      name: string;
      leaves: string[];
      root: string;
      proofs: Array<Array<{ sibling: string; position: 'left' | 'right' }>>;
    }>;
  };
  for (const c of v.cases)
    it(`${c.name}: every proof leads to the root; a wrong leaf does not`, async () => {
      for (const [i, leaf] of c.leaves.entries())
        expect(await verifyMerkleProof(leaf, c.proofs[i] ?? [], c.root)).toBe(true);
      expect(await verifyMerkleProof('ff'.repeat(32), c.proofs[0] ?? [], c.root)).toBe(false);
    });
});
