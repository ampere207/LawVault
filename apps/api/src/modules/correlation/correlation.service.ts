import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import type {
  CorrelationListQuery,
  CorrelationReviewBody,
  InternalSuggestionsBody,
} from '../../contracts/correlation';
import type {
  CorrelationSuggestion,
  Evidence,
  EvidenceMetadata,
  Prisma,
} from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import { RedisService } from '../../infra/redis.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';

type Relation = 'DUPLICATE' | 'RELATED' | 'SUPPLEMENTARY' | 'UNRELATED';
type Ev = Evidence & { metadata: EvidenceMetadata | null };

/** Extracted kinds the correlation features read (spec §13.4 B). */
const FEATURE_KINDS = [
  'ENTITIES',
  'OBJECTS',
  'PHASH',
  'OCR_TEXT',
  'TRANSCRIPT',
  'DOC_TEXT',
] as const;

/**
 * Learned correlation on the API side (spec §13.4 C): stores the worker's scored pairs as suggestions, serves the
 * review queues and turns reviews into investigator labels. Reviewed pairs are never overwritten by a re-score.
 */
@Injectable()
export class CorrelationService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly access: CaseAccess,
    private readonly redis: RedisService,
  ) {}

  // ---- user side ------------------------------------------------------------------------------------------------

  async list(
    actor: Actor,
    caseId: string,
    query: z.infer<typeof CorrelationListQuery>,
    meta: Meta,
  ) {
    const q = { ...query, queue: query.queue ?? 'suggested' };
    await this.authorize(actor, caseId, meta);
    const open = { caseId, status: 'SUGGESTED' as const };
    const where: Prisma.CorrelationSuggestionWhereInput =
      q.queue === 'suggested'
        ? { ...open, relation: { not: 'UNRELATED' } }
        : q.queue === 'uncertain'
          ? open
          : { caseId, status: { not: 'SUGGESTED' } };
    const orderBy: Prisma.CorrelationSuggestionOrderByWithRelationInput[] =
      q.queue === 'suggested'
        ? [{ confidence: 'desc' }, { id: 'asc' }]
        : q.queue === 'uncertain'
          ? [{ uncertainty: 'desc' }, { id: 'asc' }]
          : [{ reviewedAt: 'desc' }];
    const [rows, suggested, uncertain, reviewed, latest] = await Promise.all([
      this.db.correlationSuggestion.findMany({ where, orderBy, take: q.limit }),
      this.db.correlationSuggestion.count({ where: { ...open, relation: { not: 'UNRELATED' } } }),
      this.db.correlationSuggestion.count({ where: open }),
      this.db.correlationSuggestion.count({ where: { caseId, status: { not: 'SUGGESTED' } } }),
      this.db.correlationSuggestion.findFirst({
        where: { caseId },
        orderBy: { updatedAt: 'desc' },
      }),
    ]);
    await this.audit.record({
      ...actorFields(actor),
      action: 'correlation.list',
      resourceType: 'Case',
      resourceId: caseId,
      caseId,
      result: 'ALLOW',
      ...meta,
    });
    return {
      items: await this.views(rows),
      modelVersion: latest?.modelVersion ?? null,
      counts: { suggested, uncertain, reviewed },
    };
  }

  async review(actor: Actor, id: string, b: z.infer<typeof CorrelationReviewBody>, meta: Meta) {
    const s = await this.db.correlationSuggestion.findUnique({ where: { id } });
    if (!s) throw problems.notFound('Correlation suggestion');
    await this.authorize(actor, s.caseId, meta);
    if (b.decision !== 'REJECT' && b.correctedRelation)
      throw problems.validation('correctedRelation only applies to REJECT');
    if (b.decision === 'REJECT' && b.correctedRelation === s.relation)
      throw problems.validation('correctedRelation must differ from the rejected suggestion');
    const status =
      b.decision === 'CONFIRM'
        ? 'CONFIRMED'
        : b.decision === 'REJECT'
          ? 'REJECTED'
          : 'INCONCLUSIVE';
    const reviewLabel: Relation | null =
      b.decision === 'CONFIRM'
        ? s.relation
        : b.decision === 'REJECT'
          ? (b.correctedRelation ?? 'UNRELATED')
          : null;
    const updated = await this.db.correlationSuggestion.update({
      where: { id },
      data: {
        status,
        reviewLabel,
        reviewNote: b.note ?? null,
        reviewedById: actor.userId,
        reviewedAt: new Date(),
      },
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'correlation.review',
      resourceType: 'CorrelationSuggestion',
      resourceId: id,
      caseId: s.caseId,
      result: 'ALLOW',
      reason: `${status}${reviewLabel ? ` as ${reviewLabel}` : ''}`,
      ...meta,
    });
    const [view] = await this.views([updated]);
    return view;
  }

  async rescore(actor: Actor, caseId: string, meta: Meta) {
    await this.authorize(actor, caseId, meta);
    if (!config().AI_SERVICE_TOKEN)
      throw new Problem(503, 'ANALYSIS_UNAVAILABLE', 'The AI worker is not configured');
    await this.publish(caseId, meta.requestId ?? null);
    await this.audit.record({
      ...actorFields(actor),
      action: 'correlation.rescore',
      resourceType: 'Case',
      resourceId: caseId,
      caseId,
      result: 'ALLOW',
      ...meta,
    });
    return { queued: true };
  }

  /** Stream message the AI worker turns into a full re-score of the case. */
  async publish(caseId: string, requestId: string | null) {
    await this.redis.xadd(
      config().AI_JOBS_STREAM,
      'MAXLEN',
      '~',
      '10000',
      '*',
      'correlate',
      JSON.stringify({ caseId, requestId }),
    );
  }

  private async authorize(actor: Actor, caseId: string, meta: Meta) {
    const { ctx } = await this.access.load(actor, caseId);
    await this.access.enforce(
      actor,
      'correlation.review',
      ctx,
      { resourceType: 'Case', resourceId: caseId, caseId },
      meta,
    );
  }

  private async views(rows: CorrelationSuggestion[]) {
    const ids = [...new Set(rows.flatMap((r) => [r.aId, r.bId]))];
    const evs = await this.db.evidence.findMany({
      where: { id: { in: ids } },
      include: { metadata: true },
    });
    const users = await this.db.user.findMany({
      where: {
        id: {
          in: [
            ...evs.map((e) => e.uploadedById),
            ...rows.flatMap((r) => (r.reviewedById ? [r.reviewedById] : [])),
          ],
        },
      },
    });
    const names = new Map(users.map((u) => [u.id, u.name]));
    const byId = new Map(evs.map((e) => [e.id, e]));
    const item = (id: string) => {
      const e = byId.get(id);
      if (!e) throw new Error(`correlation references missing evidence ${id}`);
      return {
        id: e.id,
        code: e.code,
        title: e.title,
        mediaType: e.mediaType,
        capturedAt: e.metadata?.capturedAt?.toISOString() ?? null,
        lat: e.metadata?.lat ?? null,
        lon: e.metadata?.lon ?? null,
        deviceId: e.deviceId,
        collector: names.get(e.uploadedById) ?? null,
        sha256: e.sha256,
      };
    };
    return rows.map((r) => ({
      id: r.id,
      caseId: r.caseId,
      a: item(r.aId),
      b: item(r.bId),
      relation: r.relation,
      confidence: r.confidence,
      probs: r.probs as Record<string, number>,
      uncertainty: r.uncertainty,
      reasons: r.reasons as Array<{ feature: string; text: string; weight: number; label: string }>,
      engine: r.engine,
      modelVersion: r.modelVersion,
      status: r.status,
      reviewLabel: r.reviewLabel,
      reviewNote: r.reviewNote,
      reviewedBy: r.reviewedById ? (names.get(r.reviewedById) ?? null) : null,
      reviewedAt: r.reviewedAt?.toISOString() ?? null,
      createdAt: r.createdAt.toISOString(),
    }));
  }

  // ---- worker side ----------------------------------------------------------------------------------------------

  /**
   * Originals of a case with the metadata and extracted content the feature pipeline reads, plus what the graph
   * writer needs (P2.5): derivative lineage and the current suggestions with their review state.
   */
  async items(caseId: string) {
    const evs: Ev[] = await this.db.evidence.findMany({
      where: { caseId, kind: 'ORIGINAL', status: { not: 'DISPOSED' } },
      include: { metadata: true },
      orderBy: { createdAt: 'asc' },
    });
    const ids = evs.map((e) => e.id);
    const [extracted, links, users, suggestions] = await Promise.all([
      this.db.extractedContent.findMany({
        where: { evidenceId: { in: ids }, kind: { in: [...FEATURE_KINDS] } },
        orderBy: { createdAt: 'asc' },
      }),
      this.db.derivativeLink.findMany({ where: { parentId: { in: ids } } }),
      this.db.user.findMany({ where: { id: { in: evs.map((e) => e.uploadedById) } } }),
      this.db.correlationSuggestion.findMany({ where: { caseId }, orderBy: { id: 'asc' } }),
    ]);
    const derived = await this.db.evidence.findMany({
      where: { id: { in: links.map((l) => l.evidenceId) } },
    });
    const dById = new Map(derived.map((d) => [d.id, d]));
    const reviewers = await this.db.user.findMany({
      where: { id: { in: suggestions.flatMap((s) => (s.reviewedById ? [s.reviewedById] : [])) } },
    });
    const names = new Map([...users, ...reviewers].map((u) => [u.id, u.name]));
    return {
      caseId,
      suggestions: suggestions.map((s) => ({
        id: s.id,
        aId: s.aId,
        bId: s.bId,
        relation: s.relation,
        confidence: s.confidence,
        status: s.status,
        reviewLabel: s.reviewLabel,
        engine: s.engine,
        modelVersion: s.modelVersion,
        reasons: s.reasons,
        reviewedBy: s.reviewedById ? (names.get(s.reviewedById) ?? null) : null,
      })),
      items: evs.map((e) => ({
        id: e.id,
        code: e.code,
        title: e.title,
        mediaType: e.mediaType,
        sha256: e.sha256,
        capturedAt: e.metadata?.capturedAt?.toISOString() ?? null,
        lat: e.metadata?.lat ?? null,
        lon: e.metadata?.lon ?? null,
        accuracyM: e.metadata?.accuracyM ?? null,
        locationSource: e.metadata?.locationSource ?? null,
        deviceId: e.deviceId,
        collectorId: e.uploadedById,
        collectorName: names.get(e.uploadedById) ?? null,
        extracted: extracted
          .filter((x) => x.evidenceId === e.id)
          .map((x) => ({ kind: x.kind, text: x.text, content: x.content, runId: x.analysisRunId })),
        derivatives: links
          .filter((l) => l.parentId === e.id)
          .flatMap((l) => {
            const d = dById.get(l.evidenceId);
            return d
              ? [
                  {
                    id: d.id,
                    code: d.code,
                    name: l.name,
                    pipeline: l.pipeline,
                    jobId: l.jobId,
                    mediaType: d.mediaType,
                  },
                ]
              : [];
          }),
      })),
    };
  }

  async store(caseId: string, b: z.infer<typeof InternalSuggestionsBody>) {
    const c = await this.db.case.findUnique({ where: { id: caseId } });
    if (!c) throw problems.notFound('Case');
    const ids = [...new Set(b.suggestions.flatMap((s) => [s.aId, s.bId]))];
    const inCase = await this.db.evidence.count({ where: { id: { in: ids }, caseId } });
    if (inCase !== ids.length)
      throw problems.validation('every pair must be two evidence items of this case');
    const reviewed = new Set(
      (
        await this.db.correlationSuggestion.findMany({
          where: { caseId, status: { not: 'SUGGESTED' } },
          select: { aId: true, bId: true },
        })
      ).map((r) => `${r.aId}|${r.bId}`),
    );
    let written = 0;
    await this.db.$transaction(async (tx) => {
      for (const s of b.suggestions) {
        const [aId, bId] = s.aId < s.bId ? [s.aId, s.bId] : [s.bId, s.aId];
        if (reviewed.has(`${aId}|${bId}`)) continue; // a human decision is never overwritten
        const data = {
          relation: s.relation,
          confidence: s.confidence,
          probs: s.probs,
          uncertainty: s.uncertainty,
          reasons: s.reasons,
          features: s.features,
          engine: b.engine,
          modelVersion: b.modelVersion,
        };
        await tx.correlationSuggestion.upsert({
          where: { aId_bId: { aId, bId } },
          create: { id: uuidv7(), caseId, aId, bId, ...data },
          update: data,
        });
        written++;
      }
    });
    return { written, skippedReviewed: b.suggestions.length - written };
  }

  /** Investigator labels for `make retrain` (label_source = INVESTIGATOR); INCONCLUSIVE carries no label. */
  async labels() {
    const rows = await this.db.correlationSuggestion.findMany({
      where: { reviewLabel: { not: null } },
      orderBy: { reviewedAt: 'asc' },
    });
    return {
      labels: rows.map((r) => ({
        id: r.id,
        caseId: r.caseId,
        label: r.reviewLabel,
        features: r.features,
        modelVersion: r.modelVersion,
        reviewedAt: r.reviewedAt?.toISOString() ?? null,
      })),
    };
  }
}
