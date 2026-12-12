import { Injectable } from '@nestjs/common';
import canonicalize from 'canonicalize';
import { createHash } from 'node:crypto';
import type { Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { uuidv7 } from '../../infra/ids';
import type { OrgCode, Role } from '../../policy/policy';

export const GENESIS_HASH = '0'.repeat(64);

export interface AuditInput {
  actorUserId?: string | null;
  actorOrg?: OrgCode | null;
  actorRoles?: Role[];
  action: string;
  resourceType?: string | null;
  resourceId?: string | null;
  caseId?: string | null;
  result: 'ALLOW' | 'DENY' | 'ERROR';
  /** A decision reason code — never content, keys or tokens (spec §11.6). */
  reason?: string | null;
  ip?: string | null;
  userAgent?: string | null;
  requestId?: string | null;
}

/** Fields covered by the hash, in a canonical (RFC 8785) form. */
export function hashedFields(e: { id: string; at: Date } & AuditInput) {
  return {
    id: e.id,
    at: e.at.toISOString(),
    actorUserId: e.actorUserId ?? null,
    actorOrg: e.actorOrg ?? null,
    actorRoles: [...(e.actorRoles ?? [])].sort(),
    action: e.action,
    resourceType: e.resourceType ?? null,
    resourceId: e.resourceId ?? null,
    caseId: e.caseId ?? null,
    result: e.result,
    reason: e.reason ?? null,
    requestId: e.requestId ?? null,
  };
}

/** eventHash = SHA-256( JCS(fields) || prevHash ) — spec §11.6. */
export function chainHash(fields: ReturnType<typeof hashedFields>, prevHash: string): string {
  return createHash('sha256')
    .update(canonicalize(fields) ?? '')
    .update(prevHash)
    .digest('hex');
}

@Injectable()
export class AuditService {
  constructor(private readonly db: PrismaService) {}

  /** Append one event to the hash chain. Serialized with an advisory lock so links never fork. */
  async record(input: AuditInput, tx?: Prisma.TransactionClient): Promise<void> {
    const run = async (t: Prisma.TransactionClient) => {
      await t.$executeRaw`SELECT pg_advisory_xact_lock(7001)`;
      const last = await t.auditEvent.findFirst({
        orderBy: { seq: 'desc' },
        select: { eventHash: true },
      });
      const prevHash = last?.eventHash ?? GENESIS_HASH;
      const base = { ...input, id: uuidv7(), at: new Date(Math.floor(Date.now())) };
      await t.auditEvent.create({
        data: {
          id: base.id,
          at: base.at,
          actorUserId: input.actorUserId ?? null,
          actorOrg: input.actorOrg ?? null,
          actorRoles: input.actorRoles ?? [],
          action: input.action,
          resourceType: input.resourceType ?? null,
          resourceId: input.resourceId ?? null,
          caseId: input.caseId ?? null,
          result: input.result,
          reason: input.reason ?? null,
          ip: input.ip ?? null,
          userAgent: input.userAgent?.slice(0, 300) ?? null,
          requestId: input.requestId ?? null,
          prevHash,
          eventHash: chainHash(hashedFields(base), prevHash),
        },
      });
    };
    if (tx) await run(tx);
    else await this.db.$transaction(run);
  }

  /** Recompute the whole chain; returns the first broken link if any. */
  async verifyChain(): Promise<{ checked: number; valid: boolean; firstBrokenSeq: string | null }> {
    let prev = GENESIS_HASH;
    let checked = 0;
    let cursor: bigint | undefined;
    for (;;) {
      const page = await this.db.auditEvent.findMany({
        where: cursor === undefined ? {} : { seq: { gt: cursor } },
        orderBy: { seq: 'asc' },
        take: 1000,
      });
      const last = page.at(-1);
      if (!last) break;
      for (const e of page) {
        const expected = chainHash(
          hashedFields({
            ...e,
            actorOrg: e.actorOrg as OrgCode | null,
            actorRoles: e.actorRoles as Role[],
          }),
          prev,
        );
        if (e.prevHash !== prev || e.eventHash !== expected)
          return { checked, valid: false, firstBrokenSeq: e.seq.toString() };
        prev = e.eventHash;
        checked++;
      }
      cursor = last.seq;
    }
    return { checked, valid: true, firstBrokenSeq: null };
  }
}
