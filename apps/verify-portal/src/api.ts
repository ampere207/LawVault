/** Public API (no login): the contract is PublicVerification / PublicKeys in docs/api/openapi.yaml. */
export interface PublicVerification {
  kind: 'EVIDENCE';
  code: string;
  mediaType: string;
  sizeBytes: number;
  sha256: string;
  registeredAt: string | null;
  ledger: {
    state: 'CONFIRMED' | 'DIFFERS' | 'UNAVAILABLE' | 'NOT_REGISTERED';
    txId: string | null;
  };
  custodyEventCount: number;
  lastIntegrityCheck: { result: 'PASS' | 'FAIL' | 'UNAVAILABLE'; checkedAt: string } | null;
  integrity: 'VERIFIED' | 'UNVERIFIED' | 'MISMATCH' | 'UNAVAILABLE';
  anchor: PublicAnchorProof | null;
}
/** PublicAnchorProof: inclusion of one ledger event in a public anchor batch (spec §9.8). */
export interface PublicAnchorProof {
  batchId: number;
  network: 'POLYGON_AMOY' | 'OTS' | 'NOOP';
  status: 'PENDING' | 'SUBMITTED' | 'CONFIRMED' | 'RECORDING' | 'RECORDED' | 'FAILED';
  merkleRoot: string;
  txHash: string | null;
  chainId: number | null;
  contract: string | null;
  explorerUrl: string | null;
  anchoredAt: string | null;
  fields: {
    txId: string;
    blockNumber: number | null;
    eventType: string;
    evidenceId: string;
    seq: number;
    sha256?: string;
  };
  leaf: string;
  proof: Array<{ sibling: string; position: 'left' | 'right' }>;
}
export interface PublicKey {
  kid: string;
  alg: 'Ed25519';
  publicKey: string;
  use: 'qr' | 'dossier';
}
/** PublicDossierVerification: registered hashes of a dossier, no case content. */
export interface PublicDossierVerification {
  kind: 'DOSSIER';
  code: string;
  generatedAt: string;
  evidenceCount: number;
  pdfSha256: string;
  manifestSha256: string;
  keyId: string;
  signerCertSha256: string;
  blockers: number;
  warnings: number;
  ledger: PublicVerification['ledger'];
  anchor: PublicAnchorProof | null;
}

export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
  ) {
    super(code);
  }
}

async function get<T>(path: string): Promise<T> {
  const res = await fetch(`/api/v1${path}`, {
    headers: { accept: 'application/json' },
    credentials: 'omit',
  });
  if (!res.ok) {
    const body = (await res.json().catch(() => ({}))) as { code?: string };
    throw new ApiError(res.status, body.code ?? 'HTTP_' + res.status);
  }
  return (await res.json()) as T;
}

export const fetchKeys = () => get<{ keys: PublicKey[] }>('/public/keys');
export const fetchVerification = (token: string) =>
  get<PublicVerification>(`/public/verify/${encodeURIComponent(token)}`);
export const fetchDossierVerification = (token: string) =>
  get<PublicDossierVerification>(`/public/dossiers/verify/${encodeURIComponent(token)}`);
