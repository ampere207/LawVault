import { z } from 'zod';
import { OrgCodeSchema, RoleSchema } from './common';
import { route } from './registry';

export const AuditEventSchema = z
  .object({
    seq: z.string(),
    id: z.uuid(),
    actorUserId: z.uuid().nullable(),
    actorOrg: OrgCodeSchema.nullable(),
    actorRoles: z.array(RoleSchema),
    action: z.string(),
    resourceType: z.string().nullable(),
    resourceId: z.string().nullable(),
    caseId: z.uuid().nullable(),
    result: z.enum(['ALLOW', 'DENY', 'ERROR']),
    reason: z.string().nullable(),
    requestId: z.string().nullable(),
    at: z.iso.datetime(),
    prevHash: z.string(),
    eventHash: z.string(),
  })
  .meta({ id: 'AuditEvent' });

export const AuditQuery = z.object({
  case: z
    .uuid()
    .optional()
    .describe(
      'Only events of this case; investigators and analysts see audit for cases they are on.',
    ),
  actor: z.uuid().optional(),
  action: z.string().max(64).optional(),
  result: z.enum(['ALLOW', 'DENY', 'ERROR']).optional(),
  cursor: z.string().regex(/^\d+$/).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(50),
});

export const AuditPage = z
  .object({ items: z.array(AuditEventSchema), nextCursor: z.string().nullable() })
  .meta({ id: 'AuditPage' });

export const AuditChainReport = z
  .object({ checked: z.number().int(), valid: z.boolean(), firstBrokenSeq: z.string().nullable() })
  .meta({ id: 'AuditChainReport' });

export const AuditBatchSchema = z
  .object({
    id: z.uuid(),
    number: z.number().int(),
    fromSeq: z.string(),
    toSeq: z.string(),
    eventCount: z.number().int(),
    merkleRoot: z.string(),
    status: z.enum(['RECORDING', 'RECORDED', 'FAILED']),
    ledgerTxId: z.string().nullable(),
    lastError: z.string().nullable(),
    createdAt: z.iso.datetime(),
    recordedAt: z.iso.datetime().nullable(),
  })
  .meta({ id: 'AuditBatch' });

export const AuditBatchList = z
  .object({
    items: z.array(AuditBatchSchema),
    unbatchedEvents: z
      .number()
      .int()
      .describe('Events after the last batch, waiting for the next one.'),
  })
  .meta({ id: 'AuditBatchList' });

export const AuditBatchRun = z
  .object({ batches: z.array(AuditBatchSchema) })
  .meta({ id: 'AuditBatchRun' });

export const AuditBatchReport = z
  .object({
    batch: AuditBatchSchema,
    eventsFound: z.number().int().describe('Events now present in the batch range.'),
    recomputedRoot: z.string().nullable(),
    rootMatches: z
      .boolean()
      .describe(
        'Root recomputed from the events now equals the frozen root (and the count agrees).',
      ),
    chain: z.object({
      valid: z.boolean(),
      firstBrokenSeq: z.string().nullable(),
    }),
    ledger: z.object({
      state: z
        .enum(['MATCHES', 'DIFFERS', 'NOT_RECORDED', 'UNAVAILABLE'])
        .describe('UNAVAILABLE: the ledger could not be asked; not a mismatch.'),
      merkleRoot: z.string().nullable(),
    }),
    valid: z.boolean(),
  })
  .meta({ id: 'AuditBatchReport' });

const AuditBatchParams = z.object({ id: z.uuid() });

export const auditRoutes = {
  batches: route({
    operationId: 'auditBatches',
    method: 'get',
    path: '/audit/batches',
    summary:
      'Audit batches: Merkle roots of runs of the audit log (every 5 min or 500 events), recorded on Fabric ' +
      'and included in public anchoring (system admin).',
    tags: ['audit'],
    auth: true,
    query: z.object({ limit: z.coerce.number().int().min(1).max(100).default(20) }),
    response: { status: 200, schema: AuditBatchList },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN'],
  }),
  runBatches: route({
    operationId: 'auditRunBatches',
    method: 'post',
    path: '/audit/batches/run',
    summary:
      'Cut a batch of all waiting audit events now and record it on the ledger (system admin).',
    tags: ['audit'],
    auth: true,
    response: { status: 200, schema: AuditBatchRun },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN'],
  }),
  verifyBatch: route({
    operationId: 'auditVerifyBatch',
    method: 'get',
    path: '/audit/batches/{id}/verify',
    summary:
      'Recompute a batch from the audit events as they are now: hash links, Merkle root, and the root ' +
      'recorded on the ledger (system admin).',
    tags: ['audit'],
    auth: true,
    params: AuditBatchParams,
    response: { status: 200, schema: AuditBatchReport },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'NOT_FOUND'],
  }),
  list: route({
    operationId: 'auditList',
    method: 'get',
    path: '/audit',
    summary:
      'Audit events (system admin: all, no content; supervisor: own org; investigator / analyst: a case they are ' +
      'on, via ?case=; field officer: own actions). Cursor-paginated.',
    tags: ['audit'],
    auth: true,
    query: AuditQuery,
    response: { status: 200, schema: AuditPage },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'NOT_FOUND'],
  }),
  verifyChain: route({
    operationId: 'auditVerifyChain',
    method: 'get',
    path: '/audit/verify-chain',
    summary:
      'Recompute the audit hash chain and report the first broken link, if any (system admin).',
    tags: ['audit'],
    auth: true,
    response: { status: 200, schema: AuditChainReport },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN'],
  }),
};
