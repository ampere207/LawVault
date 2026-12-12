import { Injectable, Logger } from '@nestjs/common';
import type { z } from 'zod';
import { problems } from '../../common/problem';
import type { AlertListQuery } from '../../contracts/alerts';
import type { Alert, Prisma } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor, OrgCode, Role } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, type Meta } from '../cases/case-access.service';
import { anomalyView } from '../anomalies/anomaly-view';

export type AlertSeverity = 'INFO' | 'WARN' | 'HIGH' | 'CRITICAL';
export type AlertKind =
  | 'INSIDER_SCORE'
  | 'DENY_BURST'
  | 'INTEGRITY_MISMATCH'
  | 'OBJECT_MISSING'
  | 'STORAGE_UNAVAILABLE'
  | 'APPROVAL_PENDING'
  | 'TRANSFER_NOT_ACCEPTED'
  | 'ANCHOR_FAILED'
  | 'LEDGER_DIVERGENCE'
  | 'MALWARE_DETECTED';

export interface RaiseInput {
  severity: AlertSeverity;
  kind: AlertKind;
  /** Content-free: ids, codes and counts only (spec §11.6). */
  message: string;
  dedupeKey: string;
  caseId?: string | null;
  evidenceId?: string | null;
  subjectUserId?: string | null;
  anomalyId?: string | null;
  org?: OrgCode | null;
  recipientRoles?: Role[];
  /** Named recipients in addition to the roles (any org). */
  recipientUserIds?: string[];
  /** Also send to the lead of the alert's case (from caseId, or from evidenceId when caseId is absent). */
  notifyCaseLead?: boolean;
  details?: Record<string, unknown>;
}

const DEFAULT_RECIPIENTS: Role[] = ['SUPERVISOR', 'SYSTEM_ADMIN'];

/**
 * In-app alerts (spec §11.7). Rules elsewhere call {@link raise}; a repeated condition with the same dedupe key is
 * ignored. Recipients are the alert's roles in its org (supervisors and system admins by default) plus any named
 * users (the case lead for integrity and custody alerts); an alert about a user is never shown to (or acknowledged
 * by) that user. Delivery is by polling `GET /alerts` (no WebSocket yet).
 */
@Injectable()
export class AlertsService {
  private readonly log = new Logger(AlertsService.name);

  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
  ) {}

  /** Returns the new alert id, or null when this condition was already alerted. Never throws to the caller. */
  async raise(a: RaiseInput, tx?: Prisma.TransactionClient): Promise<string | null> {
    const id = uuidv7();
    const db = tx ?? this.db;
    try {
      let caseId = a.caseId ?? null;
      const users = new Set(a.recipientUserIds ?? []);
      if (a.notifyCaseLead) {
        if (!caseId && a.evidenceId)
          caseId =
            (
              await db.evidence.findUnique({
                where: { id: a.evidenceId },
                select: { caseId: true },
              })
            )?.caseId ?? null;
        const lead = caseId
          ? await db.case.findUnique({ where: { id: caseId }, select: { leadUserId: true } })
          : null;
        if (lead) users.add(lead.leadUserId);
      }
      // An alert about a user never goes to that user, even when they lead the case.
      if (a.subjectUserId) users.delete(a.subjectUserId);
      const res = await db.alert.createMany({
        data: [
          {
            id,
            severity: a.severity,
            kind: a.kind,
            message: a.message.slice(0, 500),
            dedupeKey: a.dedupeKey,
            caseId,
            evidenceId: a.evidenceId ?? null,
            subjectUserId: a.subjectUserId ?? null,
            anomalyId: a.anomalyId ?? null,
            org: a.org ?? null,
            recipientRoles: a.recipientRoles ?? DEFAULT_RECIPIENTS,
            recipientUserIds: [...users],
            details: (a.details ?? {}) as Prisma.InputJsonValue,
          },
        ],
        skipDuplicates: true,
      });
      if (res.count === 0) return null;
      this.log.warn(`ALERT ${a.severity} ${a.kind} ${id}`);
      return id;
    } catch (e) {
      if (tx) throw e;
      this.log.error(`alert not stored (${a.kind}): ${(e as Error).name}`);
      return null;
    }
  }

  private visible(actor: Actor): Prisma.AlertWhereInput {
    // NOT (subjectUserId = me) alone would also drop rows whose subject is NULL (SQL three-valued logic).
    return {
      AND: [
        {
          OR: [
            {
              recipientRoles: { hasSome: [...actor.roles] },
              OR: [{ org: null }, { org: actor.org }],
            },
            { recipientUserIds: { has: actor.userId } },
          ],
        },
        { OR: [{ subjectUserId: null }, { NOT: { subjectUserId: actor.userId } }] },
      ],
    };
  }

  async list(actor: Actor, q: z.infer<typeof AlertListQuery>) {
    const scope = this.visible(actor);
    const status = q.status ?? 'open';
    const where: Prisma.AlertWhereInput =
      status === 'all'
        ? scope
        : { AND: [scope, status === 'open' ? { ackAt: null } : { NOT: { ackAt: null } }] };
    const [rows, open, openHigh] = await Promise.all([
      this.db.alert.findMany({ where, orderBy: { createdAt: 'desc' }, take: q.limit }),
      this.db.alert.count({ where: { AND: [scope, { ackAt: null }] } }),
      this.db.alert.count({
        where: { AND: [scope, { ackAt: null }, { severity: { in: ['HIGH', 'CRITICAL'] } }] },
      }),
    ]);
    return { items: await this.views(rows), counts: { open, openHigh } };
  }

  async get(actor: Actor, id: string) {
    const a = await this.db.alert.findFirst({ where: { AND: [{ id }, this.visible(actor)] } });
    if (!a) throw problems.notFound('Alert');
    const [view] = await this.views([a]);
    return view;
  }

  async ack(actor: Actor, id: string, note: string | undefined, meta: Meta) {
    const a = await this.db.alert.findFirst({ where: { AND: [{ id }, this.visible(actor)] } });
    if (!a) throw problems.notFound('Alert');
    if (a.ackAt)
      throw problems.conflict('ALREADY_ACKNOWLEDGED', 'This alert was already acknowledged.');
    const updated = await this.db.alert.update({
      where: { id },
      data: { ackAt: new Date(), ackById: actor.userId, ackNote: note ?? null },
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'alert.ack',
      resourceType: 'Alert',
      resourceId: id,
      caseId: a.caseId,
      result: 'ALLOW',
      reason: `${a.severity}/${a.kind}`,
      ...meta,
    });
    const [view] = await this.views([updated]);
    return view;
  }

  async views(rows: Alert[]) {
    const anomalyIds = rows.flatMap((r) => (r.anomalyId ? [r.anomalyId] : []));
    const evIds = rows.flatMap((r) => (r.evidenceId ? [r.evidenceId] : []));
    const [anomalies, evs] = await Promise.all([
      this.db.anomaly.findMany({ where: { id: { in: anomalyIds } } }),
      this.db.evidence.findMany({ where: { id: { in: evIds } }, select: { id: true, code: true } }),
    ]);
    const userIds = [
      ...new Set(
        [
          ...rows.flatMap((r) => [r.subjectUserId, r.ackById]),
          ...anomalies.map((a) => a.reviewedById),
        ].filter((x): x is string => !!x),
      ),
    ];
    const users = await this.db.user.findMany({ where: { id: { in: userIds } } });
    const userById = new Map(users.map((u) => [u.id, u]));
    const anomalyById = new Map(anomalies.map((x) => [x.id, x]));
    const codeById = new Map(evs.map((e) => [e.id, e.code]));
    return rows.map((r) => {
      const subject = r.subjectUserId ? userById.get(r.subjectUserId) : undefined;
      const anomaly = r.anomalyId ? anomalyById.get(r.anomalyId) : undefined;
      return {
        id: r.id,
        severity: r.severity,
        kind: r.kind as AlertKind,
        message: r.message,
        caseId: r.caseId,
        evidenceId: r.evidenceId,
        evidenceCode: r.evidenceId ? (codeById.get(r.evidenceId) ?? null) : null,
        subject: subject
          ? { id: subject.id, name: subject.name, roles: subject.roles as string[] }
          : null,
        anomaly: anomaly
          ? anomalyView(
              anomaly,
              null,
              anomaly.reviewedById ? userById.get(anomaly.reviewedById)?.name : null,
            )
          : null,
        details: r.details as Record<string, unknown>,
        createdAt: r.createdAt.toISOString(),
        ackAt: r.ackAt?.toISOString() ?? null,
        ackBy: r.ackById ? (userById.get(r.ackById)?.name ?? null) : null,
        ackNote: r.ackNote,
      };
    });
  }
}
