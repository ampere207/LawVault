import canonicalize from 'canonicalize';
import { createHash } from 'node:crypto';

/**
 * Merkle trees for public anchoring (spec §9.8), RFC 6962 hashing: leafHash = SHA-256(0x00 ‖ leaf),
 * node = SHA-256(0x01 ‖ left ‖ right); an odd last node is promoted unchanged. Must agree with
 * `packages/contracts/test-vectors/merkle.json` and `lv-crypto-ts/merkle.ts` (the portal's verifier).
 */
export interface MerkleStep {
  sibling: string;
  position: 'left' | 'right';
}

export interface AnchorLeafFields {
  txId: string;
  blockNumber: number | null;
  eventType: string;
  evidenceId: string;
  seq: number;
  sha256?: string;
}

const sha = (...parts: Buffer[]) => createHash('sha256').update(Buffer.concat(parts)).digest();
const ZERO = Buffer.of(0);
const ONE = Buffer.of(1);

/** leaf = SHA-256(JCS(fields)), lowercase hex. */
export function anchorLeaf(fields: AnchorLeafFields): string {
  const json = canonicalize(fields);
  if (json === undefined) throw new Error('leaf fields are not serialisable');
  return createHash('sha256').update(json, 'utf8').digest('hex');
}

/** Root and one proof per leaf (same order as `leaves`). */
export function buildTree(leaves: string[]): { root: string; proofs: MerkleStep[][] } {
  if (leaves.length === 0) throw new Error('empty tree');
  let level: Buffer[] = leaves.map((l) => sha(ZERO, Buffer.from(l, 'hex')));
  // Each original leaf tracks which node at the current level holds it, and its proof so far.
  const track = leaves.map((_, i) => ({ at: i, proof: [] as MerkleStep[] }));
  while (level.length > 1) {
    const next: Buffer[] = [];
    level.forEach((left, i) => {
      if (i % 2 === 1) return;
      const right = level[i + 1];
      next.push(right ? sha(ONE, left, right) : left);
    });
    for (const t of track) {
      const sib = level[t.at % 2 === 0 ? t.at + 1 : t.at - 1];
      if (sib)
        t.proof.push({
          sibling: sib.toString('hex'),
          position: t.at % 2 === 0 ? 'right' : 'left',
        });
      t.at = Math.floor(t.at / 2);
    }
    level = next;
  }
  const [root] = level;
  if (!root) throw new Error('empty tree');
  return { root: root.toString('hex'), proofs: track.map((t) => t.proof) };
}

/** Folds a proof from `leaf` and returns the root it leads to. */
export function rootFromProof(leaf: string, proof: MerkleStep[]): string {
  let node = sha(ZERO, Buffer.from(leaf, 'hex'));
  for (const s of proof) {
    const sib = Buffer.from(s.sibling, 'hex');
    node = s.position === 'left' ? sha(ONE, sib, node) : sha(ONE, node, sib);
  }
  return node.toString('hex');
}
