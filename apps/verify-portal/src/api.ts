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
  anchor: string | null;
}
export interface PublicKey {
  kid: string;
  alg: 'Ed25519';
  publicKey: string;
  use: 'qr';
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
