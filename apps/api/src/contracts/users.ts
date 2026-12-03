import { z } from 'zod';
import { IdParams, OrgCodeSchema, RoleSchema, UserStatusSchema, UserSummarySchema } from './common';
import { route } from './registry';

export const UserList = z.object({ items: z.array(UserSummarySchema) }).meta({ id: 'UserList' });

export const CreateUserRequest = z
  .object({
    username: z.string().regex(/^[a-z][a-z0-9._-]{2,63}$/, 'lowercase letters, digits, . _ -'),
    name: z.string().min(2).max(120),
    email: z.email(),
    org: OrgCodeSchema,
    roles: z.array(RoleSchema).min(1),
    /** Initial password; the user must enrol TOTP at first sign-in. */
    password: z.string().min(12).max(256),
  })
  .meta({ id: 'CreateUserRequest' });

export const UpdateUserRequest = z
  .object({ roles: z.array(RoleSchema).min(1).optional(), status: UserStatusSchema.optional() })
  .refine((v) => v.roles !== undefined || v.status !== undefined, 'nothing to update')
  .meta({ id: 'UpdateUserRequest' });

export const RevokeSessionsResponse = z
  .object({ revoked: z.number().int() })
  .meta({ id: 'RevokeSessionsResponse' });

const ADMIN_ERRORS = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const userRoutes = {
  list: route({
    operationId: 'adminListUsers',
    method: 'get',
    path: '/admin/users',
    summary: 'List users (system admin).',
    tags: ['admin'],
    auth: true,
    response: { status: 200, schema: UserList },
    errors: ADMIN_ERRORS,
  }),
  create: route({
    operationId: 'adminCreateUser',
    method: 'post',
    path: '/admin/users',
    summary: 'Create a user (system admin). Requires Idempotency-Key.',
    tags: ['admin'],
    auth: true,
    body: CreateUserRequest,
    response: { status: 201, schema: UserSummarySchema },
    errors: [...ADMIN_ERRORS, 'VALIDATION_FAILED', 'USERNAME_TAKEN', 'IDEMPOTENCY_KEY_REQUIRED'],
  }),
  update: route({
    operationId: 'adminUpdateUser',
    method: 'patch',
    path: '/admin/users/{id}',
    summary: 'Change roles or status. Suspending or revoking a user also revokes their sessions.',
    tags: ['admin'],
    auth: true,
    params: IdParams,
    body: UpdateUserRequest,
    response: { status: 200, schema: UserSummarySchema },
    errors: [...ADMIN_ERRORS, 'NOT_FOUND', 'VALIDATION_FAILED', 'CANNOT_DEMOTE_SELF'],
  }),
  revokeSessions: route({
    operationId: 'adminRevokeUserSessions',
    method: 'post',
    path: '/admin/users/{id}/revoke-sessions',
    summary: "Revoke all of a user's sessions immediately.",
    tags: ['admin'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: RevokeSessionsResponse },
    errors: [...ADMIN_ERRORS, 'NOT_FOUND'],
  }),
};
