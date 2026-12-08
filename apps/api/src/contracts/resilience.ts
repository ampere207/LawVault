import { z } from 'zod';
import { PersonRefSchema } from './cases';
import { route } from './registry';

export const CopyStateSchema = z
  .enum(['HEALTHY', 'UNAVAILABLE', 'MISSING', 'CORRUPT'])
  .describe(
    'HEALTHY present and (last integrity scan) hash-matching · UNAVAILABLE backend did not answer (outage) · ' +
      'MISSING backend answered without the object · CORRUPT ciphertext SHA-256 differs from the recorded one.',
  )
  .meta({ id: 'CopyState' });

const Backend = z.enum(['IPFS', 'S3', 'LOCAL']);

export const ResilienceScanSchema = z
  .object({
    id: z.uuid(),
    kind: z.enum(['AVAILABILITY', 'INTEGRITY']),
    trigger: z.enum(['SCHEDULED', 'MANUAL', 'RECOVERY', 'INGEST', 'ON_ACCESS']),
    startedAt: z.iso.datetime(),
    finishedAt: z.iso.datetime(),
    objects: z.number().int(),
    healthy: z.number().int(),
    unavailable: z.number().int(),
    missing: z.number().int(),
    corrupt: z.number().int(),
    changed: z.number().int(),
    durationMs: z.number().int(),
  })
  .meta({ id: 'ResilienceScan' });

export const StoredCopySchema = z
  .object({
    id: z.uuid(),
    evidenceId: z.uuid(),
    evidenceCode: z.string(),
    backend: Backend,
    isPrimary: z.boolean(),
    state: CopyStateSchema,
    stateSince: z.iso.datetime().nullable().describe('When the current state was first detected.'),
    lastCheckedAt: z.iso.datetime().nullable(),
    lastVerifiedAt: z.iso
      .datetime()
      .nullable()
      .describe('Last time its hash was checked and matched.'),
    recoverable: z
      .boolean()
      .describe('MISSING or CORRUPT, and another copy of the item is HEALTHY to recover from.'),
    pendingRecoveryId: z.uuid().nullable(),
  })
  .meta({ id: 'StoredCopy' });

export const RecoveryStatusSchema = z
  .enum(['PENDING', 'EXECUTED', 'FAILED', 'REJECTED'])
  .meta({ id: 'RecoveryStatus' });

export const RecoverySchema = z
  .object({
    id: z.uuid(),
    evidenceId: z.uuid(),
    evidenceCode: z.string(),
    storageObjectId: z.uuid(),
    backend: Backend,
    condition: CopyStateSchema,
    reason: z.string(),
    status: RecoveryStatusSchema,
    requestedBy: PersonRefSchema.nullable(),
    requestedAt: z.iso.datetime(),
    decidedBy: PersonRefSchema.nullable(),
    decidedAt: z.iso.datetime().nullable(),
    decisionNote: z.string().nullable(),
    newStorageObjectId: z.uuid().nullable(),
    recoveredSha256: z
      .string()
      .nullable()
      .describe('Ciphertext SHA-256 of the restored copy, read back; equals the recorded one.'),
    failureCode: z.string().nullable(),
    executedAt: z.iso.datetime().nullable(),
  })
  .meta({ id: 'Recovery' });

export const ResilienceDashboardSchema = z
  .object({
    grid: z
      .array(
        z.object({
          backend: Backend,
          healthy: z.number().int(),
          unavailable: z.number().int(),
          missing: z.number().int(),
          corrupt: z.number().int(),
        }),
      )
      .describe('Live copies per backend and state (quarantined copies are not counted).'),
    lastAvailabilityScan: ResilienceScanSchema.nullable(),
    lastIntegrityScan: ResilienceScanSchema.nullable(),
    intervals: z.object({
      availabilitySeconds: z.number().int(),
      integritySeconds: z.number().int(),
    }),
    problems: z.array(StoredCopySchema).describe('Copies not HEALTHY, oldest detection first.'),
    recoveries: z.array(RecoverySchema),
  })
  .meta({ id: 'ResilienceDashboard' });

export const ScanRequestSchema = z
  .object({ kind: z.enum(['AVAILABILITY', 'INTEGRITY']) })
  .meta({ id: 'ScanRequest' });

export const RecoveryRequestSchema = z
  .object({
    storageObjectId: z.uuid(),
    reason: z.string().trim().min(5).max(1000),
  })
  .meta({ id: 'RecoveryRequestBody' });

export const RecoveryDecisionSchema = z
  .object({ note: z.string().trim().max(1000).optional() })
  .meta({ id: 'RecoveryDecision' });

const IdParams = z.object({ id: z.uuid() });

export const resilienceRoutes = {
  dashboard: route({
    operationId: 'resilienceDashboard',
    method: 'get',
    path: '/admin/resilience',
    summary: 'Health of every stored copy, last scans and recovery history (spec §17).',
    tags: ['resilience'],
    auth: true,
    response: { status: 200, schema: ResilienceDashboardSchema },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'],
  }),
  scan: route({
    operationId: 'runResilienceScan',
    method: 'post',
    path: '/admin/resilience/scan',
    summary: 'Run an availability or integrity scan now.',
    tags: ['resilience'],
    auth: true,
    body: ScanRequestSchema,
    response: { status: 200, schema: ResilienceScanSchema },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED', 'VALIDATION_FAILED'],
  }),
  request: route({
    operationId: 'requestRecovery',
    method: 'post',
    path: '/admin/resilience/recoveries',
    summary:
      'Ask to restore a MISSING or CORRUPT copy from a verified one; a different supervisor approves it.',
    tags: ['resilience'],
    auth: true,
    body: RecoveryRequestSchema,
    response: { status: 201, schema: RecoverySchema },
    errors: [
      'UNAUTHENTICATED',
      'FORBIDDEN',
      'MFA_REQUIRED',
      'VALIDATION_FAILED',
      'NOT_FOUND',
      'NOT_RECOVERABLE',
      'NO_HEALTHY_COPY',
    ],
  }),
  approve: route({
    operationId: 'approveRecovery',
    method: 'post',
    path: '/admin/resilience/recoveries/{id}/approve',
    summary:
      'Approve and run a recovery: copy the verified ciphertext, read it back, quarantine the bad copy, record it on the ledger.',
    tags: ['resilience'],
    auth: true,
    params: IdParams,
    body: RecoveryDecisionSchema,
    response: { status: 200, schema: RecoverySchema },
    errors: [
      'UNAUTHENTICATED',
      'FORBIDDEN',
      'MFA_REQUIRED',
      'NOT_FOUND',
      'SELF_APPROVAL',
      'ALREADY_DECIDED',
    ],
  }),
  reject: route({
    operationId: 'rejectRecovery',
    method: 'post',
    path: '/admin/resilience/recoveries/{id}/reject',
    summary: 'Reject a recovery request.',
    tags: ['resilience'],
    auth: true,
    params: IdParams,
    body: RecoveryDecisionSchema,
    response: { status: 200, schema: RecoverySchema },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED', 'NOT_FOUND', 'ALREADY_DECIDED'],
  }),
};
