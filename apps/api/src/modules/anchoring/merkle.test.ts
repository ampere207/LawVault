import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import { anchorLeaf, buildTree, rootFromProof, type MerkleStep } from './merkle';

const vectors = JSON.parse(
  readFileSync(
    resolve(__dirname, '../../../../../packages/contracts/test-vectors/merkle.json'),
    'utf8',
  ),
) as { cases: Array<{ name: string; leaves: string[]; root: string; proofs: MerkleStep[][] }> };

describe('anchor Merkle tree (shared vectors)', () => {
  for (const c of vectors.cases)
    it(c.name, () => {
      const t = buildTree(c.leaves);
      expect(t.root).toBe(c.root);
      expect(t.proofs).toEqual(c.proofs);
      c.leaves.forEach((l, i) => expect(rootFromProof(l, t.proofs[i] ?? [])).toBe(c.root));
    });

  it('a proof for another leaf does not lead to the root', () => {
    const c = vectors.cases.find((x) => x.leaves.length === 5);
    if (!c) throw new Error('5-leaf vector missing');
    const t = buildTree(c.leaves);
    expect(rootFromProof(c.leaves[1] ?? '', t.proofs[0] ?? [])).not.toBe(c.root);
  });

  it('refuses an empty batch', () => {
    expect(() => buildTree([])).toThrow();
  });

  it('leaf is SHA-256 of the JCS-canonical fields (key order does not matter)', () => {
    const fields = {
      txId: 'tx1',
      blockNumber: 7,
      eventType: 'REGISTERED',
      evidenceId: '0190a0b0-0000-7000-8000-000000000001',
      seq: 0,
      sha256: 'a'.repeat(64),
    };
    const jcs =
      '{"blockNumber":7,"eventType":"REGISTERED","evidenceId":"0190a0b0-0000-7000-8000-000000000001",' +
      `"seq":0,"sha256":"${'a'.repeat(64)}","txId":"tx1"}`;
    expect(anchorLeaf(fields)).toBe(createHash('sha256').update(jcs).digest('hex'));
  });
});
