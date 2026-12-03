import type { Org, User } from '../../generated/prisma/client';

export const toUserSummary = (u: User & { org: Org }) => ({
  id: u.id,
  username: u.username,
  name: u.name,
  email: u.email,
  org: u.org.code,
  roles: u.roles,
  status: u.status,
  mfaEnrolled: u.mfaEnrolledAt !== null,
  lastLoginAt: u.lastLoginAt?.toISOString() ?? null,
});
