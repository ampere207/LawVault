/**
 * Merkle inclusion-proof verification (RFC 6962 hashing) for ledger-event batches and public anchors.
 * Implemented in P1.5 (QR verification) / P3.6 (public anchoring). Shape fixed now so callers can be typed.
 */
export interface MerkleProof {
  leafIndex: number;
  treeSize: number;
  leafHash: string;
  path: string[];
  root: string;
}

export function verifyMerkleProof(_proof: MerkleProof): Promise<boolean> {
  return Promise.reject(new Error('not yet implemented: P1.5 QR verification'));
}
