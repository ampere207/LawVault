import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { problems } from '../../common/problem';
import type {
  AnomalyListQuery,
  AnomalyReviewBody,
  InternalAnomaliesBody,
} from '../../contracts/anomalies';
import type { Anomaly, Prisma } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';

const OPEN: Array<'OPEN' | 'ESCALATED'> = ['OPEN', 'ESCALATED'];
const REVIEWED: Array<'DISMISSED' | 'CONFIRMED'> = ['DISMISSED', 'CONFIRMED'];

/**
 * Tamper screening flags (spec §13.6). The worker posts the findings of one analysis job; reviewers dismiss,
 * escalate or confirm them. A flag never changes the evidence's status or blocks anything.
 */
@Injectable()
export class AnomaliesService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly access: CaseAccess,
  ) {}

  async list(actor: Actor, caseId: string, q: z.infer<typeof AnomalyListQuery>, meta: Meta) {
    await this.authorize(actor, caseId, meta);
    const scope: Prisma.AnomalyWhereInput = {
      caseId,
      ...(q.evidenceId ? { evidenceId: q.evidenceId } : {}),
    };
    const status = q.status ?? 'open';
    const where: Prisma.AnomalyWhereInput =
      status === 'all' ? scope : { ...scope, status: { in: status === 'open' ? OPEN : REVIEWED } };
    const [rows, open, reviewed] = await Promise.all([
      this.db.anomaly.findMany({
        where,
        orderBy: [{ score: 'desc' }, { createdAt: 'desc' }],
        take: q.limit,
      }),
      this.db.anomaly.count({ where: { ...scope, status: { in: OPEN } } }),
      this.db.anomaly.count({ where: { ...scope, status: { in: REVIEWED } } }),
    ]);
    await this.audit.record({
      ...actorFields(actor),
      action: 'anomaly.list',
      resourceType: 'Case',
      resourceId: caseId,
      caseId,
      result: 'ALLOW',
      ...meta,
    });
    return { items: await this.views(rows), counts: { open, reviewed } };
  }

  async review(actor: Actor, id: string, b: z.infer<typeof AnomalyReviewBody>, meta: Meta) {
    const a = await this.db.anomaly.findUnique({ where: { id } });
    if (!a?.caseId) throw problems.notFound('Anomaly');
    await this.authorize(actor, a.caseId, meta);
    if (a.status === 'DISMISSED' || a.status === 'CONFIRMED')
      throw problems.conflict(
        'ALREADY_REVIEWED',
        `This flag was already ${a.status.toLowerCase()}.`,
      );
    const status =
      b.decision === 'DISMISS'
        ? 'DISMISSED'
        : b.decision === 'ESCALATE'
          ? 'ESCALATED'
          : 'CONFIRMED';
    const updated = await this.db.anomaly.update({
      where: { id },
      data: { status, reviewNote: b.note, reviewedById: actor.userId, reviewedAt: new Date() },
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'anomaly.review',
      resourceType: 'Anomaly',
      resourceId: id,
      caseId: a.caseId,
      result: 'ALLOW',
      reason: `${status}: ${a.kind}/${a.rule}`,
      ...meta,
    });
    const [view] = await this.views([updated]);
    return view;
  }

  /** Worker side: replace this item's OPEN flags from the same engine; reviewed flags are kept as they are. */
  async store(jobId: string, body: z.infer<typeof InternalAnomaliesBody>) {
    const job = await this.db.analysisJob.findUnique({ where: { id: jobId } });
    if (!job) throw problems.notFound('Analysis job');
    const ev = await this.db.evidence.findUniqueOrThrow({ where: { id: job.evidenceId } });
    const created: string[] = [];
    await this.db.$transaction(async (tx) => {
      const existing = await tx.anomaly.findMany({
        where: { evidenceId: ev.id, engine: body.engine },
      });
      const byRule = new Map(existing.map((x) => [x.rule, x]));
      for (const f of body.findings) {
        const data = {
          kind: f.kind,
          score: f.score,
          summary: f.summary,
          details: f.details as Prisma.InputJsonValue,
          limitations: f.limitations,
          modelVersion: f.modelVersion,
          jobId,
        };
        const ex = byRule.get(f.rule);
        if (!ex) {
          const id = uuidv7();
          await tx.anomaly.create({
            data: {
              id,
              caseId: ev.caseId,
              evidenceId: ev.id,
              rule: f.rule,
              engine: body.engine,
              ...data,
            },
          });
          created.push(`${f.kind}/${f.rule}`);
        } else if (ex.status === 'OPEN') {
          await tx.anomaly.update({ where: { id: ex.id }, data });
        }
      }
      const keep = new Set(body.findings.map((f) => f.rule));
      const stale = existing
        .filter((x) => x.status === 'OPEN' && !keep.has(x.rule))
        .map((x) => x.id);
      if (stale.length) await tx.anomaly.deleteMany({ where: { id: { in: stale } } });
    });
    if (created.length)
      await this.audit.record({
        action: 'anomaly.flag',
        resourceType: 'Evidence',
        resourceId: ev.id,
        caseId: ev.caseId,
        result: 'ALLOW',
        reason: `${body.engine}: ${created.join(', ')}`.slice(0, 500),
      });
    const open = await this.db.anomaly.count({
      where: { evidenceId: ev.id, status: { in: OPEN } },
    });
    return { open };
  }

  private async authorize(actor: Actor, caseId: string, meta: Meta) {
    const { ctx } = await this.access.load(actor, caseId);
    await this.access.enforce(
      actor,
      'analysis.run',
      ctx,
      { resourceType: 'Case', resourceId: caseId, caseId },
      meta,
    );
  }

  private async views(rows: Anomaly[]) {
    const evIds = [...new Set(rows.flatMap((r) => (r.evidenceId ? [r.evidenceId] : [])))];
    const userIds = [...new Set(rows.flatMap((r) => (r.reviewedById ? [r.reviewedById] : [])))];
    const [evs, users] = await Promise.all([
      this.db.evidence.findMany({ where: { id: { in: evIds } } }),
      this.db.user.findMany({ where: { id: { in: userIds } } }),
    ]);
    const evById = new Map(evs.map((e) => [e.id, e]));
    const names = new Map(users.map((u) => [u.id, u.name]));
    return rows.map((r) => {
      const e = r.evidenceId ? evById.get(r.evidenceId) : undefined;
      return {
        id: r.id,
        caseId: r.caseId,
        evidence: e ? { id: e.id, code: e.code, title: e.title, mediaType: e.mediaType } : null,
        kind: r.kind,
        rule: r.rule,
        score: r.score,
        summary: r.summary,
        details: r.details as Record<string, unknown>,
        limitations: r.limitations,
        engine: r.engine,
        modelVersion: r.modelVersion,
        jobId: r.jobId,
        status: r.status,
        reviewNote: r.reviewNote,
        reviewedBy: r.reviewedById ? (names.get(r.reviewedById) ?? null) : null,
        reviewedAt: r.reviewedAt?.toISOString() ?? null,
        createdAt: r.createdAt.toISOString(),
      };
    });
  }
}
