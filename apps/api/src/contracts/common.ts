import { z } from 'zod';

export const OrgCodeSchema = z.enum(['POLICE', 'FSL', 'COURT']).meta({ id: 'OrgCode' });
export const RoleSchema = z
  .enum([
    'FIELD_OFFICER',
    'INVESTIGATOR',
    'FORENSIC_ANALYST',
    'SUPERVISOR',
    'LEGAL_REVIEWER',
    'SYSTEM_ADMIN',
  ])
  .meta({ id: 'Role' });
export const UserStatusSchema = z
  .enum(['ACTIVE', 'SUSPENDED', 'REVOKED'])
  .meta({ id: 'UserStatus' });

export const ProblemSchema = z
  .object({
    type: z.string(),
    title: z.string(),
    status: z.number().int(),
    detail: z.string().optional(),
    instance: z.string().optional(),
    code: z.string(),
    requestId: z.string().optional(),
    reason: z.string().optional(),
    requires: z.enum(['APPROVAL', 'MFA_STEP_UP']).optional(),
  })
  .meta({ id: 'Problem', description: 'RFC 9457 problem details with a stable `code`.' });

export const IdParams = z.object({ id: z.uuid() });

export const UserSummarySchema = z
  .object({
    id: z.uuid(),
    username: z.string(),
    name: z.string(),
    email: z.email(),
    org: OrgCodeSchema,
    roles: z.array(RoleSchema),
    status: UserStatusSchema,
    mfaEnrolled: z.boolean(),
    lastLoginAt: z.iso.datetime().nullable(),
  })
  .meta({ id: 'UserSummary' });
