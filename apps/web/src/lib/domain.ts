// Presentation-level domain types for design-system components (spec §8).
// API DTOs will come from the generated client (packages/api-client-ts) from P1.1 — never hand-write them.

export type TimeSource = 'DEVICE' | 'SERVER' | 'TSA' | 'LEDGER' | 'EXIF' | 'MANUAL' | 'EXTERNAL';

export interface TimeClaim {
  /** ISO-8601 with offset, or null when the value is missing. */
  value: string | null;
  source: TimeSource;
  uncertaintySec?: number;
  note?: string;
}

export type IntegrityState = 'VERIFIED' | 'PENDING' | 'MISMATCH' | 'UNAVAILABLE' | 'UNVERIFIED';

export type OrgCode = 'POLICE' | 'FSL' | 'COURT';

export type SecurityLevel = 'STRONGBOX' | 'TEE' | 'SECURE_ENCLAVE' | 'SOFTWARE';

export type Provenance =
  | { kind: 'DEVICE_SIGNED'; securityLevel: SecurityLevel }
  | { kind: 'WEB_UPLOAD' }
  | { kind: 'DERIVED'; fromCode: string }
  | { kind: 'IMPORTED' };

export type Sensitivity = 'NORMAL' | 'RESTRICTED' | 'SEALED';

export type MediaType = 'IMAGE' | 'VIDEO' | 'AUDIO' | 'DOCUMENT' | 'LOG' | 'IOT' | 'OTHER';

export type TruthLevel = 'observed' | 'suggested' | 'confirmed' | 'rejected' | 'missing';
