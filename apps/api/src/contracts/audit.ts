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

export const auditRoutes = {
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
