import { z } from 'zod';
import { IdParams, OrgCodeSchema, RoleSchema } from './common';
import { route } from './registry';

export const CaseStatusSchema = z
  .enum(['OPEN', 'UNDER_INVESTIGATION', 'CHARGESHEETED', 'CLOSED', 'ARCHIVED'])
  .meta({ id: 'CaseStatus' });
export const CaseRoleSchema = z
  .enum(['LEAD', 'MEMBER', 'ANALYST', 'REVIEWER'])
  .meta({ id: 'CaseRole' });
export const SensitivitySchema = z
  .enum(['NORMAL', 'RESTRICTED', 'SEALED'])
  .meta({ id: 'Sensitivity' });

export const PersonRefSchema = z
  .object({ id: z.uuid(), name: z.string(), username: z.string(), org: OrgCodeSchema })
  .meta({ id: 'PersonRef' });

export const CaseSummarySchema = z
  .object({
    id: z.uuid(),
    code: z.string(),
    title: z.string(),
    status: CaseStatusSchema,
    sensitivity: SensitivitySchema,
    org: OrgCodeSchema,
    policeStation: z.string(),
    firNumber: z.string().nullable(),
    offenceSections: z.array(z.string()),
    lead: PersonRefSchema,
    /** The caller's role in the case (null when they see it through their org, e.g. a supervisor). */
    myRole: CaseRoleSchema.nullable(),
    evidenceCount: z.number().int(),
    createdAt: z.iso.datetime(),
    updatedAt: z.iso.datetime(),
  })
  .meta({ id: 'CaseSummary' });

export const CaseDetailSchema = CaseSummarySchema.extend({
  description: z.string().nullable(),
  /** What the caller may do here, from the policy engine — the UI hides actions it cannot perform. */
  can: z.object({
    manageMembers: z.boolean(),
    upload: z.boolean(),
    edit: z.boolean(),
    viewCompliance: z.boolean(),
    generateDossier: z.boolean(),
  }),
}).meta({ id: 'CaseDetail' });

export const CaseList = z.object({ items: z.array(CaseSummarySchema) }).meta({ id: 'CaseList' });

const text = (max: number) => z.string().trim().min(1).max(max);

export const CreateCaseRequest = z
  .object({
    title: text(200),
    description: z.string().trim().max(5000).optional(),
    firNumber: z.string().trim().max(64).optional(),
    policeStation: text(200),
    offenceSections: z.array(text(64)).max(50).optional(),
    sensitivity: SensitivitySchema.default('NORMAL'),
  })
  .meta({ id: 'CreateCaseRequest' });

export const UpdateCaseRequest = z
  .object({
    title: text(200).optional(),
    description: z.string().trim().max(5000).nullable().optional(),
    firNumber: z.string().trim().max(64).nullable().optional(),
    policeStation: text(200).optional(),
    offenceSections: z.array(text(64)).max(50).optional(),
    status: CaseStatusSchema.optional(),
    sensitivity: SensitivitySchema.optional(),
  })
  .refine((v) => Object.values(v).some((x) => x !== undefined), 'nothing to update')
  .meta({ id: 'UpdateCaseRequest' });

export const CaseMemberSchema = z
  .object({
    user: PersonRefSchema,
    roles: z.array(RoleSchema),
    caseRole: CaseRoleSchema,
    addedAt: z.iso.datetime(),
  })
  .meta({ id: 'CaseMember' });
export const CaseMemberList = z
  .object({ items: z.array(CaseMemberSchema) })
  .meta({ id: 'CaseMemberList' });

export const AddCaseMemberRequest = z
  .object({ userId: z.uuid(), caseRole: CaseRoleSchema.exclude(['LEAD']) })
  .meta({ id: 'AddCaseMemberRequest' });

export const CaseMemberParams = z.object({ id: z.uuid(), userId: z.uuid() });

/** People who can be added to a case (active, non-admin users). */
export const CandidateList = z
  .object({ items: z.array(PersonRefSchema.extend({ roles: z.array(RoleSchema) })) })
  .meta({ id: 'CaseMemberCandidateList' });

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const caseRoutes = {
  list: route({
    operationId: 'listCases',
    method: 'get',
    path: '/cases',
    summary: 'Cases the caller is an active member of.',
    tags: ['cases'],
    auth: true,
    response: { status: 200, schema: CaseList },
    errors: AUTHED,
  }),
  create: route({
    operationId: 'createCase',
    method: 'post',
    path: '/cases',
    summary: 'Open a case; the creator becomes its lead. Requires Idempotency-Key.',
    tags: ['cases'],
    auth: true,
    body: CreateCaseRequest,
    response: { status: 201, schema: CaseDetailSchema },
    errors: [...AUTHED, 'VALIDATION_FAILED', 'IDEMPOTENCY_KEY_REQUIRED'],
  }),
  get: route({
    operationId: 'getCase',
    method: 'get',
    path: '/cases/{id}',
    summary: 'Case details.',
    tags: ['cases'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: CaseDetailSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  update: route({
    operationId: 'updateCase',
    method: 'patch',
    path: '/cases/{id}',
    summary: 'Edit a case (case lead or a supervisor of the owning org).',
    tags: ['cases'],
    auth: true,
    params: IdParams,
    body: UpdateCaseRequest,
    response: { status: 200, schema: CaseDetailSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED'],
  }),
  members: route({
    operationId: 'listCaseMembers',
    method: 'get',
    path: '/cases/{id}/members',
    summary: 'Active members of a case.',
    tags: ['cases'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: CaseMemberList },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  candidates: route({
    operationId: 'listCaseMemberCandidates',
    method: 'get',
    path: '/cases/{id}/member-candidates',
    summary: 'Active users who can be added to the case (for case managers).',
    tags: ['cases'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: CandidateList },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  addMember: route({
    operationId: 'addCaseMember',
    method: 'post',
    path: '/cases/{id}/members',
    summary: 'Add a member (case lead or org supervisor). Requires Idempotency-Key.',
    tags: ['cases'],
    auth: true,
    params: IdParams,
    body: AddCaseMemberRequest,
    response: { status: 201, schema: CaseMemberSchema },
    errors: [
      ...AUTHED,
      'NOT_FOUND',
      'VALIDATION_FAILED',
      'ALREADY_MEMBER',
      'USER_NOT_ELIGIBLE',
      'IDEMPOTENCY_KEY_REQUIRED',
    ],
  }),
  removeMember: route({
    operationId: 'removeCaseMember',
    method: 'delete',
    path: '/cases/{id}/members/{userId}',
    summary: 'Remove a member (membership history is kept). The lead cannot be removed.',
    tags: ['cases'],
    auth: true,
    params: CaseMemberParams,
    response: { status: 204, schema: null },
    errors: [...AUTHED, 'NOT_FOUND', 'CANNOT_REMOVE_LEAD'],
  }),
};
