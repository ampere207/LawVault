import { z } from 'zod';
import { CaseStatusSchema, PersonRefSchema, SensitivitySchema } from './cases';
import { IdParams, OrgCodeSchema } from './common';
import { route } from './registry';

export const MediaTypeSchema = z
  .enum(['IMAGE', 'VIDEO', 'AUDIO', 'DOCUMENT', 'LOG', 'IOT', 'OTHER'])
  .meta({ id: 'MediaType' });
export const EvidenceStatusSchema = z
  .enum([
    'RECEIVED',
    'VERIFYING',
    'REGISTERED',
    'REJECTED',
    'IN_CUSTODY',
    'TRANSFER_PENDING',
    'UNDER_EXAMINATION',
    'SUBMITTED_TO_COURT',
    'DISPOSAL_PENDING',
    'DISPOSED',
  ])
  .meta({ id: 'EvidenceStatus' });
export const EvidenceSourceSchema = z
  .enum(['DEVICE_SIGNED', 'WEB_UPLOAD', 'DERIVED', 'IMPORTED'])
  .meta({ id: 'EvidenceSource' });
export const IntegrityStateSchema = z
  .enum(['VERIFIED', 'UNVERIFIED', 'MISMATCH', 'UNAVAILABLE'])
  .meta({ id: 'IntegrityState' });

const Sha256 = z.string().regex(/^[0-9a-f]{64}$/, 'lowercase hex SHA-256');

/** Spec §8.3: every displayed time carries its source and uncertainty. */
export const TimeClaimSchema = z
  .object({
    value: z.iso.datetime(),
    source: z.enum(['DEVICE', 'SERVER', 'TSA', 'LEDGER', 'EXIF', 'MANUAL', 'EXTERNAL']),
    uncertaintySec: z.number().int().nullable(),
  })
  .meta({ id: 'TimeClaim' });

export const EvidenceSummarySchema = z
  .object({
    id: z.uuid(),
    code: z.string(),
    caseId: z.uuid(),
    title: z.string(),
    mediaType: MediaTypeSchema,
    mimeType: z.string(),
    sizeBytes: z.number().int(),
    sha256: Sha256,
    originalFilename: z.string(),
    sensitivity: SensitivitySchema,
    status: EvidenceStatusSchema,
    integrity: IntegrityStateSchema,
    lastVerifiedAt: z.iso.datetime().nullable(),
    source: EvidenceSourceSchema,
    /** Recorded on the permissioned ledger (P1.3). False = stored and verified off-chain only. */
    onLedger: z.boolean(),
    /** Org currently holding custody. */
    holderOrg: OrgCodeSchema.nullable(),
    uploadedBy: PersonRefSchema,
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'EvidenceSummary' });

export const StorageCopySchema = z
  .object({
    backend: z.enum(['IPFS', 'S3', 'LOCAL']),
    isPrimary: z.boolean(),
    /** IPFS CID or object key — of the ciphertext, so it reveals nothing about the content. */
    locator: z.string(),
    ciphertextSha256: Sha256,
    state: z.enum(['HEALTHY', 'UNAVAILABLE', 'MISSING', 'CORRUPT']),
    lastVerifiedAt: z.iso.datetime().nullable(),
  })
  .meta({ id: 'StorageCopy' });

export const IntegrityCheckSchema = z
  .object({
    id: z.uuid(),
    backend: z.enum(['IPFS', 'S3', 'LOCAL']).nullable(),
    trigger: z.enum(['INGEST', 'ON_ACCESS', 'SCHEDULED', 'MANUAL', 'RECOVERY']),
    result: z.enum(['PASS', 'FAIL', 'UNAVAILABLE']),
    scope: z.enum(['PLAINTEXT', 'CIPHERTEXT']),
    detail: z.string().nullable(),
    durationMs: z.number().int(),
    checkedAt: z.iso.datetime(),
  })
  .meta({ id: 'IntegrityCheck' });

export const MalwareScanSchema = z
  .object({
    result: z
      .enum(['CLEAN', 'DETECTED', 'NOT_SCANNED'])
      .describe(
        'As the scanner reported it. NOT_SCANNED means no scan happened; it never means clean.',
      ),
    engine: z
      .string()
      .nullable()
      .describe('Engine / signature database version / date, as the scanner reported.'),
    signature: z.string().nullable(),
    reason: z
      .string()
      .nullable()
      .describe(
        'Why no scan happened: NOT_CONFIGURED, UNREACHABLE, TIMEOUT, TOO_LARGE, SCANNER_ERROR.',
      ),
    trigger: z.enum(['INGEST', 'ON_DEMAND']),
    scannedAt: z.iso.datetime(),
    review: z
      .object({
        decision: z.enum(['RELEASE', 'KEEP_BLOCKED']),
        reason: z.string(),
        reviewer: z.string(),
        at: z.iso.datetime(),
      })
      .nullable()
      .describe('The latest supervisor decision on this scan.'),
    blocked: z
      .boolean()
      .describe('Downloads are blocked: a detection with no RELEASE decision yet.'),
  })
  .meta({ id: 'MalwareScan' });

export const MalwareReviewRequest = z
  .object({
    decision: z.enum(['RELEASE', 'KEEP_BLOCKED']),
    reason: z.string().trim().min(5).max(500),
  })
  .meta({ id: 'MalwareReviewRequest' });

export const EvidenceDetailSchema = EvidenceSummarySchema.extend({
  description: z.string().nullable(),
  caseCode: z.string(),
  caseStatus: CaseStatusSchema,
  metadata: z.object({
    capturedAt: TimeClaimSchema.nullable(),
    receivedAt: TimeClaimSchema,
    location: z
      .object({
        lat: z.number(),
        lon: z.number(),
        accuracyM: z.number().nullable(),
        source: z.enum(['GPS', 'NETWORK', 'MANUAL', 'EXIF', 'NONE']),
      })
      .nullable(),
    missingFields: z.array(z.string()),
    userNotes: z.string().nullable(),
    /**
     * Declared type vs the file's first bytes (checked at ingest). `agrees` is null when the bytes match no known
     * signature, or for items registered before the check existed.
     */
    contentType: z.object({ detected: z.string().nullable(), agrees: z.boolean().nullable() }),
  }),
  storage: z.array(StorageCopySchema),
  recentChecks: z.array(IntegrityCheckSchema),
  malwareScan: MalwareScanSchema.nullable().describe(
    'Latest malware scan; null for items registered before scanning existed.',
  ),
  can: z.object({
    viewContent: z.boolean(),
    verify: z.boolean(),
    reviewMalware: z.boolean().describe('May re-scan the item and decide on a detection.'),
  }),
}).meta({ id: 'EvidenceDetail' });

export const EvidenceList = z
  .object({ items: z.array(EvidenceSummarySchema), nextCursor: z.uuid().nullable() })
  .meta({ id: 'EvidenceList' });

export const EvidenceListQuery = z.object({
  type: MediaTypeSchema.optional(),
  source: EvidenceSourceSchema.optional(),
  integrity: IntegrityStateSchema.optional(),
  /** Matches title, code or original filename. */
  q: z.string().trim().max(200).optional(),
  cursor: z.uuid().optional(),
  limit: z.coerce.number().int().min(1).max(100).default(50),
});

export const VerifyResponse = z
  .object({ integrity: IntegrityStateSchema, checks: z.array(IntegrityCheckSchema) })
  .meta({ id: 'VerifyEvidenceResponse' });

export const UploadStateSchema = z
  .enum(['RECEIVING', 'FINALIZING', 'DONE', 'FAILED'])
  .meta({ id: 'UploadState' });

export const CreateUploadRequest = z
  .object({
    filename: z.string().trim().min(1).max(255),
    mimeType: z
      .string()
      .regex(/^[a-z0-9][a-z0-9!#$&^_.+-]*\/[a-z0-9][a-z0-9!#$&^_.+-]*$/i, 'type/subtype')
      .max(127),
    sizeBytes: z.number().int().min(0),
    /** SHA-256 of the file computed in the browser before upload; the server re-hashes and compares. */
    sha256: Sha256,
    title: z.string().trim().min(1).max(200).optional(),
    description: z.string().trim().max(5000).optional(),
    sensitivity: SensitivitySchema.default('NORMAL'),
  })
  .meta({ id: 'CreateUploadRequest' });

export const UploadSessionSchema = z
  .object({
    id: z.uuid(),
    caseId: z.uuid(),
    /** tus 1.0 upload URL (HEAD/PATCH with Tus-Resumable: 1.0.0 and the bearer token). */
    uploadUrl: z.string(),
    state: UploadStateSchema,
    offset: z.number().int(),
    sizeBytes: z.number().int(),
    evidenceId: z.uuid().nullable(),
    failureCode: z.string().nullable(),
    expiresAt: z.iso.datetime(),
  })
  .meta({ id: 'UploadSession' });

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const evidenceRoutes = {
  list: route({
    operationId: 'listCaseEvidence',
    method: 'get',
    path: '/cases/{id}/evidence',
    summary: 'Evidence in a case, newest first.',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    query: EvidenceListQuery,
    response: { status: 200, schema: EvidenceList },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED'],
  }),
  get: route({
    operationId: 'getEvidence',
    method: 'get',
    path: '/evidence/{id}',
    summary: 'Evidence metadata, storage copies and recent integrity checks.',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: EvidenceDetailSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  content: route({
    operationId: 'getEvidenceContent',
    method: 'get',
    path: '/evidence/{id}/content',
    summary:
      'Decrypted original bytes. Served only after the stored copy fully verifies (primary, else replica); ' +
      'X-Evidence-Sha256 carries the registered fingerprint for client-side re-hashing (of the whole file). ' +
      'A single `Range: bytes=…` is answered with 206 and Content-Range after the same full verification ' +
      '(If-Range with the ETag is honoured; other range forms get the whole file); a start past the end is 416. ' +
      'RESTRICTED/SEALED items carry X-LV-Watermark (percent-encoded viewer name, username, server time and ' +
      'request reference) for the client to show over the preview.',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: null, binary: true },
    errors: [
      ...AUTHED,
      'APPROVAL_REQUIRED',
      'NOT_FOUND',
      'INTEGRITY_MISMATCH',
      'STORAGE_UNAVAILABLE',
      'KEY_UNAVAILABLE',
      'RANGE_NOT_SATISFIABLE',
      'MALWARE_REVIEW_PENDING',
    ],
  }),
  rescan: route({
    operationId: 'rescanEvidence',
    method: 'post',
    path: '/evidence/{id}/malware-scan',
    summary:
      'Scan the original bytes for malware again (supervisor). Needs a policy-checked key release; the result is ' +
      'appended, never replacing an earlier one.',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: MalwareScanSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'INTEGRITY_MISMATCH', 'STORAGE_UNAVAILABLE', 'DISPOSED'],
  }),
  reviewMalware: route({
    operationId: 'reviewMalware',
    method: 'post',
    path: '/evidence/{id}/malware-review',
    summary:
      'Supervisor decision on the latest detection: RELEASE unblocks downloads, KEEP_BLOCKED records that it ' +
      'stays blocked. The item is never changed or deleted.',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    body: MalwareReviewRequest,
    response: { status: 200, schema: MalwareScanSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'NOTHING_TO_REVIEW'],
  }),
  verify: route({
    operationId: 'verifyEvidence',
    method: 'post',
    path: '/evidence/{id}/verify',
    summary: 'On-demand integrity check of every stored copy (decrypt + re-hash).',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: VerifyResponse },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  createUpload: route({
    operationId: 'createUpload',
    method: 'post',
    path: '/cases/{id}/uploads',
    summary:
      'Start a resumable web upload; returns a tus URL (HEAD/PATCH, not part of this document). ' +
      'Requires Idempotency-Key.',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    body: CreateUploadRequest,
    response: { status: 201, schema: UploadSessionSchema },
    errors: [
      ...AUTHED,
      'NOT_FOUND',
      'VALIDATION_FAILED',
      'CASE_CLOSED',
      'UPLOAD_TOO_LARGE',
      'IDEMPOTENCY_KEY_REQUIRED',
    ],
  }),
  getUpload: route({
    operationId: 'getUpload',
    method: 'get',
    path: '/uploads/{id}',
    summary: "Status of one of the caller's uploads (poll until DONE or FAILED).",
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: UploadSessionSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
};
