import { z } from 'zod';
import { PersonRefSchema } from './cases';
import { OrgCodeSchema } from './common';
import { EvidenceStatusSchema, EvidenceSummarySchema } from './evidence';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];
const LEDGER = ['LEDGER_REFUSED', 'LEDGER_BUSY', 'NOT_ON_LEDGER'];

export const CustodyEventSchema = z
  .object({
    seq: z.number().int(),
    type: z.string(),
    actorOrg: OrgCodeSchema,
    actor: PersonRefSchema.nullable(),
    actorRole: z.string(),
    fromOrg: OrgCodeSchema.nullable(),
    toOrg: OrgCodeSchema.nullable(),
    toUser: PersonRefSchema.nullable(),
    reason: z.string().nullable(),
    refSeq: z.number().int().nullable(),
    ledgerTxId: z.string(),
    blockNumber: z
      .string()
      .nullable()
      .describe('Fabric block (decimal string); null for replayed receipts.'),
    occurredAt: z.iso.datetime().describe('Ledger transaction timestamp.'),
  })
  .meta({ id: 'CustodyEvent' });

export const QueuedLedgerOpSchema = z
  .object({
    id: z.uuid(),
    fn: z.string(),
    state: z.enum(['PENDING', 'FAILED']),
    attempts: z.number().int(),
    lastError: z.string().nullable(),
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'QueuedLedgerOp' });

export const ApprovalNeedSchema = z
  .enum(['NONE', 'REQUIRED', 'REQUESTED', 'APPROVED'])
  .describe(
    'NONE: no approval needed. REQUIRED: request one first. REQUESTED: waiting for a decision. ' +
      'APPROVED: an approved request will be used.',
  )
  .meta({ id: 'ApprovalNeed' });

export const CustodyTimelineSchema = z
  .object({
    evidenceId: z.uuid(),
    status: EvidenceStatusSchema,
    onLedger: z.boolean(),
    holderOrg: OrgCodeSchema.nullable(),
    holder: PersonRefSchema.nullable(),
    pending: z
      .object({
        seq: z.number().int(),
        kind: z.enum(['TRANSFER', 'COURT']),
        toOrg: OrgCodeSchema,
        toUser: PersonRefSchema.nullable(),
      })
      .nullable(),
    events: z.array(CustodyEventSchema),
    queued: z
      .array(QueuedLedgerOpSchema)
      .describe('Submissions not yet committed (never shown as done).'),
    legalHold: z.boolean(),
    can: z
      .object({
        initiateTransfer: z.boolean(),
        accept: z.boolean(),
        reject: z.boolean(),
        cancel: z.boolean(),
        setLegalHold: z.boolean(),
        releaseLegalHold: z.boolean(),
        dispose: z.boolean(),
      })
      .describe('Steps the caller may start now, directly or after an approval (see `approvals`).'),
    approvals: z
      .object({
        crossOrgTransfer: ApprovalNeedSchema.describe(
          'For a transfer to another organisation; see `transfers` for destinations already requested.',
        ),
        transfers: z.array(
          z.object({ toOrg: OrgCodeSchema, state: z.enum(['REQUESTED', 'APPROVED']) }),
        ),
        setLegalHold: ApprovalNeedSchema,
        releaseLegalHold: ApprovalNeedSchema,
        dispose: ApprovalNeedSchema,
      })
      .describe('Whether each step needs an approval and how far the caller’s request has got.'),
  })
  .meta({ id: 'CustodyTimeline' });

export const CustodyResultSchema = z
  .object({
    outcome: z
      .enum(['COMMITTED', 'QUEUED'])
      .describe(
        'QUEUED: the ledger was unreachable; the step is kept and retried, not yet in effect.',
      ),
    timeline: CustodyTimelineSchema,
  })
  .meta({ id: 'CustodyResult' });

export const CustodyInboxItemSchema = z
  .object({
    evidence: EvidenceSummarySchema,
    caseCode: z.string(),
    pending: z
      .object({
        seq: z.number().int(),
        kind: z.enum(['TRANSFER', 'COURT']),
        fromOrg: OrgCodeSchema.nullable(),
      })
      .nullable(),
  })
  .meta({ id: 'CustodyInboxItem' });

export const CustodyInboxSchema = z
  .object({
    incoming: z
      .array(CustodyInboxItemSchema)
      .describe('Pending steps addressed to the caller (or their org).'),
    holding: z.array(CustodyInboxItemSchema).describe('Items the caller currently holds.'),
  })
  .meta({ id: 'CustodyInbox' });

export const InitiateTransferRequest = z
  .object({
    toOrg: OrgCodeSchema,
    toUserId: z.uuid().optional(),
    reason: z.string().trim().min(3).max(1000),
  })
  .meta({ id: 'InitiateTransferRequest' });

export const RespondTransferRequest = z
  .object({ reason: z.string().trim().min(3).max(1000).optional() })
  .meta({ id: 'RespondTransferRequest' });

export const RejectTransferRequest = z
  .object({ reason: z.string().trim().min(3).max(1000) })
  .meta({ id: 'RejectTransferRequest' });

export const ReasonRequest = z
  .object({ reason: z.string().trim().min(3).max(1000) })
  .meta({ id: 'ReasonRequest' });

export const TransferParams = z.object({ id: z.uuid(), seq: z.coerce.number().int().min(1) });
const EvidenceParams = z.object({ id: z.uuid() });

const step = (
  operationId: string,
  verb: string,
  summary: string,
  body: typeof RespondTransferRequest | typeof RejectTransferRequest = RespondTransferRequest,
) =>
  route({
    operationId,
    method: 'post',
    path: `/evidence/{id}/custody/transfers/{seq}/${verb}`,
    summary,
    tags: ['custody'],
    auth: true,
    params: TransferParams,
    body,
    response: { status: 200, schema: CustodyResultSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', ...LEDGER],
  });

export const custodyRoutes = {
  inbox: route({
    operationId: 'getCustodyInbox',
    method: 'get',
    path: '/custody/inbox',
    summary:
      'Transfers waiting for the caller and items the caller holds (newest first, 100 each).',
    tags: ['custody'],
    auth: true,
    response: { status: 200, schema: CustodyInboxSchema },
    errors: AUTHED,
  }),
  timeline: route({
    operationId: 'getCustody',
    method: 'get',
    path: '/evidence/{id}/custody',
    summary: 'Custody timeline mirrored from the ledger, plus submissions still waiting for it.',
    tags: ['custody'],
    auth: true,
    params: EvidenceParams,
    response: { status: 200, schema: CustodyTimelineSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  initiate: route({
    operationId: 'initiateTransfer',
    method: 'post',
    path: '/evidence/{id}/custody/transfers',
    summary:
      'Start a custody transfer. The holder changes only when the recipient accepts; nothing changes until the ' +
      'ledger commits.',
    tags: ['custody'],
    auth: true,
    params: EvidenceParams,
    body: InitiateTransferRequest,
    response: { status: 200, schema: CustodyResultSchema },
    errors: [
      ...AUTHED,
      'APPROVAL_REQUIRED',
      'NOT_FOUND',
      'VALIDATION_FAILED',
      'UNKNOWN_RECIPIENT',
      ...LEDGER,
    ],
  }),
  accept: step(
    'acceptTransfer',
    'accept',
    'Recipient accepts a pending transfer and becomes the holder.',
  ),
  reject: step(
    'rejectTransfer',
    'reject',
    'Recipient refuses a pending transfer (reason required).',
    RejectTransferRequest,
  ),
  cancel: step('cancelTransfer', 'cancel', 'Holder withdraws a pending transfer.'),
  setLegalHold: route({
    operationId: 'setLegalHold',
    method: 'post',
    path: '/evidence/{id}/custody/legal-hold',
    summary:
      'Place a legal hold (blocks disposition). Supervisors set it directly; others need an approved request.',
    tags: ['custody'],
    auth: true,
    params: EvidenceParams,
    body: ReasonRequest,
    response: { status: 200, schema: CustodyResultSchema },
    errors: [...AUTHED, 'APPROVAL_REQUIRED', 'NOT_FOUND', 'VALIDATION_FAILED', ...LEDGER],
  }),
  releaseLegalHold: route({
    operationId: 'releaseLegalHold',
    method: 'post',
    path: '/evidence/{id}/custody/legal-hold/release',
    summary: 'Release a legal hold. Always needs an approval from another supervisor.',
    tags: ['custody'],
    auth: true,
    params: EvidenceParams,
    body: ReasonRequest,
    response: { status: 200, schema: CustodyResultSchema },
    errors: [...AUTHED, 'APPROVAL_REQUIRED', 'NOT_FOUND', 'VALIDATION_FAILED', ...LEDGER],
  }),
  dispose: route({
    operationId: 'disposeEvidence',
    method: 'post',
    path: '/evidence/{id}/custody/dispose',
    summary:
      'Dispose of an item: needs a two-person approval and no legal hold. After the ledger commits, the content ' +
      'keys are destroyed (crypto-shredding); the record and history stay. Copies already downloaded cannot be ' +
      'recalled.',
    tags: ['custody'],
    auth: true,
    params: EvidenceParams,
    body: ReasonRequest,
    response: { status: 200, schema: CustodyResultSchema },
    errors: [
      ...AUTHED,
      'APPROVAL_REQUIRED',
      'LEGAL_HOLD',
      'NOT_FOUND',
      'VALIDATION_FAILED',
      ...LEDGER,
    ],
  }),
};
