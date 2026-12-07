import { generateSecret } from 'otplib';
import type { PrismaClient, Role } from '../generated/prisma/client';
import { hashPassword, seal } from '../modules/auth/crypto';
import { uuidv7 } from '../infra/ids';

export const ORGS = [
  { code: 'POLICE', mspId: 'PoliceMSP', name: 'Karnataka State Police (demo)' },
  { code: 'FSL', mspId: 'FSLMSP', name: 'Forensic Science Laboratory, Mysuru (demo)' },
  { code: 'COURT', mspId: 'CourtMSP', name: 'District Court, Mysuru (demo)' },
] as const;

/** Fictional personas (spec §3.3, §23.4). */
export const PERSONAS: Array<{
  username: string;
  name: string;
  email: string;
  org: 'POLICE' | 'FSL' | 'COURT';
  roles: Role[];
}> = [
  {
    username: 'ravi.officer',
    name: 'SI Ravi Kumar',
    email: 'ravi.officer@lawvault.test',
    org: 'POLICE',
    roles: ['FIELD_OFFICER'],
  },
  {
    username: 'meera.investigator',
    name: 'Inspector Meera Rao',
    email: 'meera.investigator@lawvault.test',
    org: 'POLICE',
    roles: ['INVESTIGATOR'],
  },
  {
    username: 'arjun.analyst',
    name: 'Arjun Shetty',
    email: 'arjun.analyst@lawvault.test',
    org: 'FSL',
    roles: ['FORENSIC_ANALYST'],
  },
  {
    username: 'kavya.supervisor',
    name: 'DSP Kavya Nair',
    email: 'kavya.supervisor@lawvault.test',
    org: 'POLICE',
    roles: ['SUPERVISOR'],
  },
  // Second supervisor (P3.1): the two-person rule for disposition needs two approvers besides the requester.
  {
    username: 'rohan.supervisor',
    name: 'ACP Rohan Das',
    email: 'rohan.supervisor@lawvault.test',
    org: 'POLICE',
    roles: ['SUPERVISOR'],
  },
  {
    username: 'priya.court',
    name: 'Priya Menon',
    email: 'priya.court@lawvault.test',
    org: 'COURT',
    roles: ['LEGAL_REVIEWER'],
  },
  {
    username: 'suresh.admin',
    name: 'Admin Suresh',
    email: 'suresh.admin@lawvault.test',
    org: 'POLICE',
    roles: ['SYSTEM_ADMIN'],
  },
];

/**
 * Idempotent: creates missing orgs and personas only. Returns the TOTP secrets of users it created so dev tooling
 * can print them once. Never use in production.
 */
export async function seedCore(
  db: PrismaClient,
  opts: { password: string; mfaKey: Buffer; enrollMfa: boolean },
) {
  const orgIds: Record<string, string> = {};
  for (const o of ORGS) {
    const org = await db.org.upsert({
      where: { code: o.code },
      update: {},
      create: { id: uuidv7(), ...o },
    });
    orgIds[o.code] = org.id;
  }
  const created: Array<{ username: string; totpSecret: string | null }> = [];
  const passwordHash = await hashPassword(opts.password);
  for (const p of PERSONAS) {
    if (await db.user.findUnique({ where: { username: p.username }, select: { id: true } }))
      continue;
    const orgId = orgIds[p.org];
    if (!orgId) throw new Error(`seed: unknown org ${p.org} for ${p.username}`);
    const secret = opts.enrollMfa ? generateSecret() : null;
    await db.user.create({
      data: {
        id: uuidv7(),
        orgId,
        username: p.username,
        name: p.name,
        email: p.email,
        roles: p.roles,
        passwordHash,
        ...(secret ? { mfaSecretEnc: seal(opts.mfaKey, secret), mfaEnrolledAt: new Date() } : {}),
      },
    });
    created.push({ username: p.username, totpSecret: secret });
  }
  return { orgIds, created };
}
