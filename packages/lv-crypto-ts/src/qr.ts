/**
 * Signed QR verification tokens (spec §15.3). Parsing and signature checks arrive in P1.5.
 */
export interface QrToken {
  version: number;
  kind: 'EVIDENCE' | 'DOSSIER';
  id: string;
  sha256: string;
  issuedAt: string;
  signature: string;
}

export function parseQrToken(_raw: string): QrToken {
  throw new Error('not yet implemented: P1.5 QR verification');
}
