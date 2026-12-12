import { Controller, Get, HttpCode, Param, Post, Query, Req } from '@nestjs/common';
import type { FastifyRequest } from 'fastify';
import { problems } from '../../common/problem';
import { parse } from '../../common/validate';
import { auditRoutes } from '../../contracts';
import type { Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { can, type Actor } from '../../policy/policy';
import { CurrentActor } from '../auth/decorators';
import { reqMeta } from '../auth/request-meta';
import { caseCtx } from '../cases/case-access.service';
import { AuditBatchService } from './audit-batch.service';
import { AuditService } from './audit.service';

@Controller('audit')
export class AuditController {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly batches: AuditBatchService,
  ) {}

  private async deny(actor: Actor, reason: string, req: FastifyRequest) {
    await this.audit.record({
      actorUserId: actor.userId,
      actorOrg: actor.org,
      actorRoles: [...actor.roles],
      action: 'audit.view',
      result: 'DENY',
      reason,
      ...reqMeta(req),
    });
    return problems.forbidden(reason);
  }

  @Get()
  async list(@Query() query: unknown, @CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    const q = parse(auditRoutes.list.query, query);
    // Widest scope the actor's roles allow: system > org > case (with ?case=, members only) > own.
    let scope: 'system' | 'org' | 'case' | 'own' | undefined = (['system', 'org'] as const).find(
      (s) => can(actor, 'audit.view', { auditScope: s }).allow,
    );
    if (!scope && q.case) {
      const c = await this.db.case.findUnique({ where: { id: q.case }, include: { org: true } });
      if (!c) throw problems.notFound('Case');
      const m = await this.db.caseMember.findFirst({
        where: { caseId: q.case, userId: actor.userId, removedAt: null },
      });
      if (can(actor, 'audit.view', { ...caseCtx(actor, c, m), auditScope: 'case' }).allow)
        scope = 'case';
    }
    if (!scope && can(actor, 'audit.view', { auditScope: 'own' }).allow) scope = 'own';
    if (!scope) throw await this.deny(actor, 'AUDIT_SCOPE', req);
    const where: Prisma.AuditEventWhereInput = {
      ...(scope === 'org' ? { actorOrg: actor.org } : {}),
      ...(scope === 'own' ? { actorUserId: actor.userId } : {}),
      ...(q.case ? { caseId: q.case } : {}),
      ...(q.actor ? { actorUserId: scope === 'own' ? actor.userId : q.actor } : {}),
      ...(q.action ? { action: q.action } : {}),
      ...(q.result ? { result: q.result } : {}),
      ...(q.cursor ? { seq: { lt: BigInt(q.cursor) } } : {}),
    };
    const rows = await this.db.auditEvent.findMany({
      where,
      orderBy: { seq: 'desc' },
      take: q.limit + 1,
    });
    const page = rows.slice(0, q.limit);
    return {
      // ip and userAgent are omitted from the listing: decision records only (spec §11.6).
      items: page.map((e) => ({
        seq: e.seq.toString(),
        id: e.id,
        actorUserId: e.actorUserId,
        actorOrg: e.actorOrg,
        actorRoles: e.actorRoles,
        action: e.action,
        resourceType: e.resourceType,
        resourceId: e.resourceId,
        caseId: e.caseId,
        result: e.result,
        reason: e.reason,
        requestId: e.requestId,
        at: e.at.toISOString(),
        prevHash: e.prevHash,
        eventHash: e.eventHash,
      })),
      nextCursor: rows.length > q.limit ? (page.at(-1)?.seq.toString() ?? null) : null,
    };
  }

  @Get('verify-chain')
  async verifyChain(@CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    if (!can(actor, 'audit.view', { auditScope: 'system' }).allow)
      throw await this.deny(actor, 'AUDIT_SCOPE', req);
    return this.audit.verifyChain();
  }

  @Get('batches')
  async batchList(
    @Query() query: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    if (!can(actor, 'audit.view', { auditScope: 'system' }).allow)
      throw await this.deny(actor, 'AUDIT_SCOPE', req);
    return this.batches.list(parse(auditRoutes.batches.query, query).limit);
  }

  @Post('batches/run')
  @HttpCode(200)
  async runBatches(@CurrentActor() actor: Actor, @Req() req: FastifyRequest) {
    if (!can(actor, 'audit.view', { auditScope: 'system' }).allow)
      throw await this.deny(actor, 'AUDIT_SCOPE', req);
    await this.audit.record({
      actorUserId: actor.userId,
      actorOrg: actor.org,
      actorRoles: [...actor.roles],
      action: 'audit.batch.run',
      result: 'ALLOW',
      ...reqMeta(req),
    });
    const cut = await this.batches.cycle(true);
    return { batches: cut.map((b) => this.batches.view(b)) };
  }

  @Get('batches/:id/verify')
  async verifyBatch(
    @Param() params: unknown,
    @CurrentActor() actor: Actor,
    @Req() req: FastifyRequest,
  ) {
    if (!can(actor, 'audit.view', { auditScope: 'system' }).allow)
      throw await this.deny(actor, 'AUDIT_SCOPE', req);
    return this.batches.verify(parse(auditRoutes.verifyBatch.params, params).id);
  }
}
