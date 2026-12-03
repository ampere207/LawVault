import { z } from 'zod';
import { OrgCodeSchema, RoleSchema, UserSummarySchema } from './common';
import { route } from './registry';

export const LoginRequest = z
  .object({ username: z.string().min(3).max(64), password: z.string().min(1).max(256) })
  .meta({ id: 'LoginRequest' });
export const LoginResponse = z
  .object({
    stage: z.enum(['MFA_VERIFY', 'MFA_ENROLL']),
    /** Short-lived token proving the password step; only usable for the MFA endpoints. */
    mfaToken: z.string(),
  })
  .meta({ id: 'LoginResponse' });

export const MfaEnrollRequest = z.object({ mfaToken: z.string() }).meta({ id: 'MfaEnrollRequest' });
export const MfaEnrollResponse = z
  .object({ otpauthUri: z.string(), secret: z.string(), issuer: z.string(), account: z.string() })
  .meta({ id: 'MfaEnrollResponse' });

export const MfaVerifyRequest = z
  .object({ mfaToken: z.string(), code: z.string().regex(/^\d{6}$/, '6 digits') })
  .meta({ id: 'MfaVerifyRequest' });

export const AuthUser = z
  .object({
    id: z.uuid(),
    username: z.string(),
    name: z.string(),
    org: OrgCodeSchema,
    roles: z.array(RoleSchema),
  })
  .meta({ id: 'AuthUser' });

export const TokenResponse = z
  .object({
    accessToken: z.string(),
    expiresIn: z.number().int(),
    user: AuthUser,
    /** Mobile clients only (X-Client: mobile). Web clients receive it as an httpOnly cookie instead. */
    refreshToken: z.string().optional(),
  })
  .meta({ id: 'TokenResponse' });

export const RefreshRequest = z.object({ refreshToken: z.string().optional() }).meta({
  id: 'RefreshRequest',
  description: 'Mobile sends the refresh token in the body; web uses the cookie + X-CSRF-Token.',
});

export const authRoutes = {
  login: route({
    operationId: 'authLogin',
    method: 'post',
    path: '/auth/login',
    summary: 'Password step of sign-in. Always followed by TOTP.',
    tags: ['auth'],
    auth: false,
    body: LoginRequest,
    response: { status: 200, schema: LoginResponse },
    errors: ['INVALID_CREDENTIALS', 'ACCOUNT_LOCKED', 'ACCOUNT_INACTIVE', 'RATE_LIMITED'],
  }),
  mfaEnroll: route({
    operationId: 'authMfaEnroll',
    method: 'post',
    path: '/auth/mfa/enroll',
    summary: 'First sign-in: create a TOTP secret to scan into an authenticator app.',
    tags: ['auth'],
    auth: false,
    body: MfaEnrollRequest,
    response: { status: 200, schema: MfaEnrollResponse },
    errors: ['MFA_TOKEN_INVALID', 'MFA_ALREADY_ENROLLED'],
  }),
  mfaVerify: route({
    operationId: 'authMfaVerify',
    method: 'post',
    path: '/auth/mfa/verify',
    summary: 'TOTP step. Issues the access token and the rotating refresh token.',
    tags: ['auth'],
    auth: false,
    body: MfaVerifyRequest,
    response: { status: 200, schema: TokenResponse },
    errors: [
      'MFA_TOKEN_INVALID',
      'MFA_INVALID',
      'MFA_NOT_ENROLLED',
      'ACCOUNT_LOCKED',
      'RATE_LIMITED',
    ],
  }),
  refresh: route({
    operationId: 'authRefresh',
    method: 'post',
    path: '/auth/refresh',
    summary:
      'Rotate the refresh token and get a new access token. Reusing an old token revokes the session.',
    tags: ['auth'],
    auth: false,
    body: RefreshRequest,
    response: { status: 200, schema: TokenResponse },
    errors: ['REFRESH_INVALID', 'REFRESH_REUSED', 'SESSION_REVOKED', 'CSRF_FAILED'],
  }),
  logout: route({
    operationId: 'authLogout',
    method: 'post',
    path: '/auth/logout',
    summary: 'Revoke the current session.',
    tags: ['auth'],
    auth: true,
    response: { status: 204, schema: null },
    errors: ['UNAUTHENTICATED'],
  }),
  me: route({
    operationId: 'authMe',
    method: 'get',
    path: '/auth/me',
    summary: 'The signed-in user.',
    tags: ['auth'],
    auth: true,
    response: { status: 200, schema: UserSummarySchema },
    errors: ['UNAUTHENTICATED', 'SESSION_REVOKED'],
  }),
};
