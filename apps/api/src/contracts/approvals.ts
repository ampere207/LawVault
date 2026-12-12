import { z } from 'zod';
import { PersonRefSchema } from './cases';
import { OrgCodeSchema } from './common';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];
const LEDGER = ['LEDGER_REFUSED', 'LEDGER_BUSY', 'NOT_ON_LEDGER'];

export const ApprovalKindSchema = z
  .enum(['TRANSFER', 'LEGAL_HOLD_SET', 'LEGAL_HOLD_RELEASE', 'DISPOSITION', 'SEALED_ACCESS'])
  .meta({ id: 'ApprovalKind' });

export const ApprovalStatusSchema = z
  .enum(['PENDING', 'APPROVED', 'REJECTED', 'CANCELLED', 'EXECUTED', 'EXPIRED'])
  .describe('EXPIRED is derived: an unused request past expiresAt.')
  .meta({ id: 'ApprovalStatus' });

export const ApprovalSchema = z
  .object({
    id: z.uuid(),
    kind: ApprovalKindSchema,
    status: ApprovalStatusSchema,
    evidence: z.object({ id: z.uuid(), code: z.string(), title: z.string() }),
    caseCode: z.string(),
    requester: PersonRefSchema.nullable(),
    toOrg: OrgCodeSchema.nullable(),
    reason: z.string(),
    required: z.number().int().describe('Approvals needed (two for disposition).'),
    approvedCount: z.number().int(),
    decisions: z.array(
      z.object({
        user: PersonRefSchema.nullable(),
        decision: z.enum(['APPROVE', 'REJECT']),
        note: z.string().nullable(),
        at: z.iso.datetime(),
      }),
    ),
    expiresAt: z.iso.datetime(),
    createdAt: z.iso.datetime(),
    ledgerTxId: z.string(),
    can: z.object({ decide: z.boolean(), cancel: z.boolean() }),
  })
  .meta({ id: 'Approval' });

export const ApprovalListSchema = z
  .object({ items: z.array(ApprovalSchema) })
  .meta({ id: 'ApprovalList' });

export const ApprovalResultSchema = z
  .object({
    outcome: z
      .enum(['COMMITTED', 'QUEUED'])
      .describe('QUEUED: the ledger was unreachable; retried automatically, not yet in effect.'),
    approval: ApprovalSchema.nullable(),
  })
  .meta({ id: 'ApprovalResult' });

export const CreateApprovalRequest = z
  .object({
    kind: ApprovalKindSchema,
    evidenceId: z.uuid(),
    toOrg: OrgCodeSchema.optional().describe('Destination, for TRANSFER only.'),
    reason: z.string().trim().min(5).max(1000),
  })
  .meta({ id: 'CreateApprovalRequest' });

export const DecideApprovalRequest = z
  .object({
    decision: z.enum(['APPROVE', 'REJECT']),
    note: z.string().trim().min(3).max(1000).optional(),
  })
  .refine((v) => v.decision === 'APPROVE' || !!v.note, {
    message: 'A rejection needs a note',
    path: ['note'],
  })
  .meta({ id: 'DecideApprovalRequest' });

export const ApprovalListQuery = z.object({
  view: z
    .enum(['pending', 'mine'])
    .default('pending')
    .describe('pending: requests the caller may decide now; mine: requests the caller made.'),
});

const IdParams = z.object({ id: z.uuid() });

export const ApprovalPolicySchema = z
  .object({
    kind: ApprovalKindSchema,
    requiredApprovers: z.number().int().describe('Distinct supervisors who must approve.'),
    ttlHours: z.number().int().describe('How long a new request stays open.'),
    minimumApprovers: z
      .number()
      .int()
      .describe('Fixed in the chaincode; a policy can never go below it.'),
    updatedAt: z.iso.datetime(),
    updatedBy: PersonRefSchema.nullable(),
  })
  .meta({ id: 'ApprovalPolicy' });

export const ApprovalPolicyListSchema = z
  .object({
    items: z.array(ApprovalPolicySchema),
    maxApprovers: z.number().int(),
    maxTtlHours: z.number().int(),
  })
  .meta({ id: 'ApprovalPolicyList' });

export const UpdateApprovalPolicyRequest = z
  .object({
    requiredApprovers: z.number().int().min(1).max(5),
    ttlHours: z.number().int().min(1).max(72),
    reason: z.string().trim().min(5).max(500),
  })
  .meta({ id: 'UpdateApprovalPolicyRequest' });

const KindParams = z.object({ kind: ApprovalKindSchema });

export const approvalPolicyRoutes = {
  list: route({
    operationId: 'listApprovalPolicies',
    method: 'get',
    path: '/approval-policies',
    summary:
      'Approval policies per kind (spec §11.4): approver count and validity (supervisors, admin).',
    tags: ['approvals'],
    auth: true,
    response: { status: 200, schema: ApprovalPolicyListSchema },
    errors: AUTHED,
  }),
  update: route({
    operationId: 'updateApprovalPolicy',
    method: 'patch',
    path: '/approval-policies/{kind}',
    summary:
      'Change an approval policy (system admin). Applies to new requests only; the chaincode minimum and ' +
      '72 h ceiling still hold. Audited with the old and new values.',
    tags: ['approvals'],
    auth: true,
    params: KindParams,
    body: UpdateApprovalPolicyRequest,
    response: { status: 200, schema: ApprovalPolicySchema },
    errors: [...AUTHED, 'VALIDATION_FAILED', 'BELOW_MINIMUM'],
  }),
};

export const approvalRoutes = {
  list: route({
    operationId: 'listApprovals',
    method: 'get',
    path: '/approvals',
    summary: 'Approval requests waiting for the caller, or made by the caller (newest first, 100).',
    tags: ['approvals'],
    auth: true,
    query: ApprovalListQuery,
    response: { status: 200, schema: ApprovalListSchema },
    errors: [...AUTHED, 'VALIDATION_FAILED'],
  }),
  create: route({
    operationId: 'createApproval',
    method: 'post',
    path: '/approvals',
    summary:
      'Request approval for a step that needs it (cross-org transfer, legal hold, disposition, sealed access). ' +
      'Recorded on the ledger.',
    tags: ['approvals'],
    auth: true,
    body: CreateApprovalRequest,
    response: { status: 201, schema: ApprovalResultSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'NOT_NEEDED', ...LEDGER],
  }),
  decide: route({
    operationId: 'decideApproval',
    method: 'post',
    path: '/approvals/{id}/decide',
    summary:
      'A supervisor approves or rejects. The requester can never decide; nobody counts twice.',
    tags: ['approvals'],
    auth: true,
    params: IdParams,
    body: DecideApprovalRequest,
    response: { status: 200, schema: ApprovalResultSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'NOT_DECIDABLE', ...LEDGER],
  }),
  cancel: route({
    operationId: 'cancelApproval',
    method: 'post',
    path: '/approvals/{id}/cancel',
    summary: 'The requester withdraws a request that has not been used.',
    tags: ['approvals'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: ApprovalResultSchema },
    errors: [...AUTHED, 'NOT_FOUND', ...LEDGER],
  }),
};
