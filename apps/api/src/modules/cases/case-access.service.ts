import { Injectable } from '@nestjs/common';
import { problems } from '../../common/problem';
import type { Case, CaseMember, Org } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { can, type Action, type Actor, type Decision, type ResourceCtx } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';

export type Meta = { ip?: string | null; userAgent?: string | null; requestId?: string | null };

export type LoadedCase = Case & { org: Org };

export const actorFields = (a: Actor) => ({
  actorUserId: a.userId,
  actorOrg: a.org,
  actorRoles: [...a.roles],
});

/**
 * Loads a case with the caller's membership and turns it into a policy {@link ResourceCtx}. Every fine-grained
 * decision on cases and evidence goes through {@link authorize}, which audits denials (spec §11.3, §11.6).
 *
 * Until custody transfers exist (P1.4) nothing is "shared" with another org, so `sharedWithActor` is false and
 * court/FSL users see only cases they are members of through policies that accept membership.
 */
@Injectable()
export class CaseAccess {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
  ) {}

  async load(actor: Actor, caseId: string) {
    const c = await this.db.case.findUnique({ where: { id: caseId }, include: { org: true } });
    if (!c) throw problems.notFound('Case');
    const membership = await this.db.caseMember.findFirst({
      where: { caseId, userId: actor.userId, removedAt: null },
    });
    return { case: c, membership, ctx: caseCtx(actor, c, membership) };
  }

  decide(actor: Actor, action: Action, ctx: ResourceCtx): Decision {
    return can(actor, action, ctx);
  }

  /** Throws 403 (audited) unless allowed. */
  async enforce(
    actor: Actor,
    action: Action,
    ctx: ResourceCtx,
    target: { resourceType: string; resourceId: string; caseId: string },
    meta: Meta,
  ) {
    const d = can(actor, action, ctx);
    if (!d.allow) {
      await this.audit.record({
        ...actorFields(actor),
        action,
        ...target,
        result: 'DENY',
        reason: d.reason,
        ...meta,
      });
      throw problems.forbidden(d.reason, d.requires);
    }
    return d;
  }

  async authorize(
    actor: Actor,
    action: Action,
    caseId: string,
    meta: Meta,
    extra: ResourceCtx = {},
  ) {
    const loaded = await this.load(actor, caseId);
    const ctx = { ...loaded.ctx, ...extra };
    await this.enforce(
      actor,
      action,
      ctx,
      { resourceType: 'Case', resourceId: caseId, caseId },
      meta,
    );
    return { ...loaded, ctx };
  }
}

export function caseCtx(actor: Actor, c: LoadedCase, m: CaseMember | null): ResourceCtx {
  return {
    isCaseMember: !!m,
    isCaseLead: m?.caseRole === 'LEAD' || c.leadUserId === actor.userId,
    caseInActorOrg: c.org.code === actor.org,
    // A field officer added to the case is assigned to it (task-level assignment arrives with tasks).
    isAssigned: !!m,
    sharedWithActor: false,
    sensitivity: c.sensitivity,
  };
}
