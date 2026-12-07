import { canonicalBytes } from './jcs.ts';
import { hashesEqual, sha256Hex } from './sha256.ts';

/**
 * Merkle inclusion proofs for public anchoring (spec §9.8), RFC 6962 hashing:
 * leafHash = SHA-256(0x00 ‖ leaf), node = SHA-256(0x01 ‖ left ‖ right); an odd last node is promoted unchanged,
 * so it contributes no proof step at that level. Proof steps run from the leaf up to the root.
 */
export interface MerkleStep {
  /** Sibling node, lowercase hex. */
  sibling: string;
  /** Which side the sibling is on. */
  position: 'left' | 'right';
}

/** The ledger-event fields a leaf commits to (spec §9.8). `sha256` only for events that register bytes. */
export interface AnchorLeafFields {
  txId: string;
  blockNumber: number | null;
  eventType: string;
  evidenceId: string;
  seq: number;
  sha256?: string;
}

const hexToBytes = (hex: string) => {
  if (!/^([0-9a-f]{2})*$/.test(hex)) throw new Error('not lowercase hex');
  return Uint8Array.from(hex.match(/../g) ?? [], (b) => parseInt(b, 16));
};
const concat = (...parts: Uint8Array[]) => {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let at = 0;
  for (const p of parts) {
    out.set(p, at);
    at += p.length;
  }
  return out;
};

/** leaf = SHA-256(JCS(fields)), lowercase hex. */
export function anchorLeaf(fields: AnchorLeafFields): Promise<string> {
  return sha256Hex(canonicalBytes(fields));
}

/** Folds a proof from `leaf` (hex) and returns the root it leads to. */
export async function merkleRootFromProof(leaf: string, proof: MerkleStep[]): Promise<string> {
  let node = await sha256Hex(concat(Uint8Array.of(0), hexToBytes(leaf)));
  for (const step of proof) {
    const sib = hexToBytes(step.sibling);
    const cur = hexToBytes(node);
    node = await sha256Hex(
      step.position === 'left'
        ? concat(Uint8Array.of(1), sib, cur)
        : concat(Uint8Array.of(1), cur, sib),
    );
  }
  return node;
}

/** True when `proof` connects `leaf` to `root`. Never throws for malformed input. */
export async function verifyMerkleProof(
  leaf: string,
  proof: MerkleStep[],
  root: string,
): Promise<boolean> {
  try {
    return hashesEqual(await merkleRootFromProof(leaf, proof), root);
  } catch {
    return false;
  }
}
