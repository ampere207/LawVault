import type { FieldValues, PartKey } from './template';

/**
 * Suggested values for a s.63 certificate from what LawVault recorded (spec §14.5). Only facts held in the
 * register, the enrolled-device record and the ledger are used; anything else (parentage, address, lawful control,
 * date, time and place of signing) is left for the person who signs. Every value says where it came from, and the
 * person can change any of it.
 */
export interface AutofillInput {
  part: PartKey;
  evidence: {
    code: string;
    title: string;
    sha256: string;
    mediaType: string;
    mimeType: string;
    sizeBytes: bigint;
    originalFilename: string;
    source: string;
    registeredTxId: string | null;
    registeredAt: Date | null;
  };
  device: {
    id: string;
    platform: string;
    model: string;
    securityLevel: string;
    registeredTxId: string | null;
  } | null;
  capture: {
    capturedAt: Date | null;
    capturedAtSource: string | null;
    uncertaintySec: number | null;
  } | null;
  tsa: { tsaName: string; genTime: Date; verified: boolean } | null;
  signerName: string | null;
  /** Integrity checks, newest first (Part B examination details). */
  checks: Array<{ result: string; checkedAt: Date; scope: string }>;
  custody: Array<{
    seq: number;
    type: string;
    toOrg: string | null;
    occurredAt: Date;
    ledgerTxId: string;
  }>;
}

export interface Suggested {
  value: string | string[];
  source: string;
}
export interface ContextFact {
  label: string;
  value: string;
  source: string;
}

const MOBILE = /^(android|ios)$/i;

export function autofill(i: AutofillInput): {
  values: Record<string, Suggested>;
  context: ContextFact[];
} {
  const e = i.evidence;
  const values: Record<string, Suggested> = {
    hashValue: { value: e.sha256, source: 'Evidence register (SHA-256 computed on receipt)' },
    hashAlgorithms: { value: ['SHA256'], source: 'LawVault hashes every item with SHA-256' },
  };
  if (i.signerName)
    values.name = {
      value: i.signerName,
      source: 'Your LawVault account (change it if someone else signs)',
    };
  if (i.device) {
    if (MOBILE.test(i.device.platform))
      values.sources = {
        value: ['Mobile'],
        source: `Enrolled capture device (${i.device.platform})`,
      };
    values.makeModel = {
      value: i.device.model,
      source: 'Model reported by the device at enrolment (a device claim)',
    };
  }
  const other = [
    `LawVault evidence ${e.code}, "${e.title}", original file name ${e.originalFilename}, ${e.mimeType}, ${e.sizeBytes} bytes.`,
    ...(i.device
      ? [
          `Captured with LawVault on enrolled device ${i.device.id} (key held in ${i.device.securityLevel}` +
            `${i.device.registeredTxId ? `, device registered on ledger tx ${i.device.registeredTxId}` : ''}).`,
        ]
      : [
          `Received by ${e.source === 'WEB_UPLOAD' ? 'web upload' : e.source.toLowerCase()}; the originating device is not recorded.`,
        ]),
    ...(e.registeredTxId
      ? [`Hash registered on the LawVault ledger, tx ${e.registeredTxId}.`]
      : []),
  ];
  if (i.part === 'B' && i.checks.length)
    other.push(
      `Integrity checks: ${i.checks
        .slice(0, 3)
        .map((c) => `${c.result} on ${c.checkedAt.toISOString()} (${c.scope})`)
        .join('; ')}.`,
    );
  values.otherInfo = { value: other.join(' '), source: 'Evidence register and ledger' };

  const context: ContextFact[] = [
    { label: 'Evidence', value: `${e.code} — ${e.title}`, source: 'Evidence register' },
    {
      label: 'Capture time',
      value: i.capture?.capturedAt
        ? `${i.capture.capturedAt.toISOString()}${
            i.capture.uncertaintySec ? ` ±${i.capture.uncertaintySec}s` : ''
          }`
        : 'Not recorded',
      source: i.capture?.capturedAtSource
        ? `Source: ${i.capture.capturedAtSource} (a claim)`
        : 'Missing',
    },
    {
      label: 'Trusted timestamp',
      value: i.tsa
        ? `${i.tsa.genTime.toISOString()}${i.tsa.verified ? '' : ' (not verified)'}`
        : 'None',
      source: i.tsa ? `TSA token from ${i.tsa.tsaName}` : 'No RFC 3161 token on record',
    },
    {
      label: 'Registered',
      value: e.registeredAt ? e.registeredAt.toISOString() : 'Not yet on the ledger',
      source: e.registeredTxId ? `Ledger tx ${e.registeredTxId}` : 'Ledger',
    },
    ...i.custody.map((c) => ({
      label: `Custody #${c.seq}`,
      value: `${c.type}${c.toOrg ? ` → ${c.toOrg}` : ''} at ${c.occurredAt.toISOString()}`,
      source: `Ledger tx ${c.ledgerTxId}`,
    })),
  ];
  return { values, context };
}

/** The values a new draft starts from: the suggestions, nothing else. */
export const startingValues = (s: Record<string, Suggested>): FieldValues =>
  Object.fromEntries(Object.entries(s).map(([k, v]) => [k, v.value]));
