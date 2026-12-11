import {
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import { config } from '../../common/config';
import type { Prisma } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor, OrgCode } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, type Meta } from '../cases/case-access.service';
import { AlertsService } from './alerts.service';
import {
  type AuditRow,
  deviceKey,
  denyBursts,
  extract,
  type Features,
  istDay,
  type Lookups,
} from './insider-features';
import { InsiderScorer } from './insider-scorer';

const DAY = 86_400_000;
const HISTORY_DAYS = 30;
const SWEEP_LOOKBACK = 60 * 60_000;
export const INSIDER_RULE = (day: string) => `insider-iforest:${day}`;

/**
 * Insider-threat scoring (spec §13.7) and the "≥ 5 DENY in 10 min" rule (spec §11.7). Features come from audit
 * metadata only; the AI service sees an opaque key per user-day, never names or ids. A flag is an
 * `Anomaly(kind=INSIDER_ACCESS)` plus a HIGH alert to supervisors other than the flagged user. Human review only.
 */
@Injectable()
export class InsiderService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly log = new Logger(InsiderService.name);
  private timers: NodeJS.Timeout[] = [];
  private running: Promise<unknown> = Promise.resolve();

  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly alerts: AlertsService,
    private readonly scorer: InsiderScorer,
  ) {}

  onApplicationBootstrap() {
    const c = config();
    if (c.ALERT_DENY_SWEEP_INTERVAL > 0)
      this.timers.push(
        setInterval(
          () => void this.denySweep().catch(() => null),
          c.ALERT_DENY_SWEEP_INTERVAL * 1000,
        ),
      );
    if (c.INSIDER_SCORE_INTERVAL > 0)
      this.timers.push(
        setInterval(
          () => void this.serial(() => this.run(null, 1)).catch(() => null),
          c.INSIDER_SCORE_INTERVAL * 1000,
        ),
      );
    for (const t of this.timers) t.unref();
  }

  async onModuleDestroy() {
    for (const t of this.timers) clearInterval(t);
    await this.running.catch(() => null);
  }

  private serial<T>(fn: () => Promise<T>): Promise<T> {
    const p = this.running.catch(() => null).then(fn);
    this.running = p;
    return p;
  }

  /** Manual run (`POST /admin/insider/run`): audited as the caller. */
  runAs(actor: Actor, days: number, meta: Meta) {
    return this.serial(() => this.run({ actor, meta }, days));
  }

  async run(by: { actor: Actor; meta: Meta } | null, days: number, now = new Date()) {
    const to = istDay(now);
    const from = istDay(new Date(now.getTime() - (days - 1) * DAY));
    const windowStart = new Date(`${from}T00:00:00+05:30`);
    const histStart = new Date(windowStart.getTime() - HISTORY_DAYS * DAY);
    const rows: AuditRow[] = await this.db.auditEvent.findMany({
      where: { at: { gte: histStart }, actorUserId: { not: null } },
      select: {
        actorUserId: true,
        actorOrg: true,
        action: true,
        result: true,
        reason: true,
        resourceType: true,
        resourceId: true,
        caseId: true,
        ip: true,
        userAgent: true,
        at: true,
      },
      orderBy: { seq: 'asc' },
      take: 500_000,
    });
    const hist = rows.filter((r) => r.at < windowStart);
    const win = rows.filter((r) => r.at >= windowStart);

    const knownDevices = new Map<string, Set<string>>();
    for (const r of hist) {
      if (!r.actorUserId) continue;
      const s = knownDevices.get(r.actorUserId) ?? new Set<string>();
      s.add(deviceKey(r));
      knownDevices.set(r.actorUserId, s);
    }
    const evIds = [
      ...new Set(
        rows.flatMap((r) => (r.resourceType === 'Evidence' && r.resourceId ? [r.resourceId] : [])),
      ),
    ];
    const caseIds = [...new Set(rows.flatMap((r) => (r.caseId ? [r.caseId] : [])))];
    const [evs, cases] = await Promise.all([
      this.db.evidence.findMany({
        where: { id: { in: evIds } },
        select: { id: true, sensitivity: true },
      }),
      this.db.case.findMany({
        where: { id: { in: caseIds } },
        select: { id: true, org: { select: { code: true } } },
      }),
    ]);
    const lookups: Lookups = {
      evidenceSensitivity: new Map(evs.map((e) => [e.id, e.sensitivity])),
      caseOrg: new Map(cases.map((c) => [c.id, c.org.code])),
      knownDevices,
    };
    const scored = extract(win, lookups);
    // Reviewed-as-concerning days never become "normal" training data.
    const concerning = new Set(
      (
        await this.db.anomaly.findMany({
          where: { kind: 'INSIDER_ACCESS', status: { in: ['CONFIRMED', 'ESCALATED'] } },
          select: { userId: true, rule: true },
        })
      ).map((a) => `${a.userId}|${a.rule}`),
    );
    const history: Features[] = extract(hist, { ...lookups, knownDevices: new Map() })
      .filter((d) => !concerning.has(`${d.userId}|${INSIDER_RULE(d.day)}`))
      .map((d) => d.features);

    const denyBursts = await this.denySweep(now);
    if (scored.length === 0) {
      await this.record(by, `scored=0 flagged=0`);
      return {
        from,
        to,
        scored: 0,
        flagged: 0,
        alertsRaised: 0,
        denyBursts,
        engine: 'insider-iforest',
        modelVersion: 'n/a (no activity in window)',
        threshold: 0,
      };
    }

    const res = await this.scorer.score(
      scored.map((d, i) => ({ key: `r${i}`, day: d.day, features: d.features })),
      history,
    );
    const users = await this.users(scored.map((d) => d.userId));
    let flagged = 0;
    let raised = 0;
    for (const r of res.results) {
      if (!r.flagged) continue;
      flagged++;
      const d = scored[Number(r.key.slice(1))];
      if (!d) continue;
      const u = users.get(d.userId);
      const details = {
        day: d.day,
        features: d.features,
        events: d.events,
        reasons: r.reasons,
        threshold: res.threshold,
        trainedOn: res.trainedOn,
      } as unknown as Prisma.InputJsonValue;
      const summary =
        `Unusual access pattern on ${d.day} (IST), flagged for supervisor review: ` +
        (r.reasons
          .slice(0, 3)
          .map((x) => `${x.label} ${x.value} (typical up to ${x.typical})`)
          .join('; ') || 'an unusual combination of activity features');
      const anomalyId = await this.db.$transaction(async (tx) => {
        const ex = await tx.anomaly.findFirst({
          where: { kind: 'INSIDER_ACCESS', userId: d.userId, rule: INSIDER_RULE(d.day) },
        });
        if (ex) {
          if (ex.status === 'OPEN')
            await tx.anomaly.update({
              where: { id: ex.id },
              data: { score: r.score, summary, details, modelVersion: res.modelVersion },
            });
          return ex.id;
        }
        const id = uuidv7();
        await tx.anomaly.create({
          data: {
            id,
            userId: d.userId,
            kind: 'INSIDER_ACCESS',
            rule: INSIDER_RULE(d.day),
            score: r.score,
            summary,
            details,
            limitations: res.limitations,
            engine: res.engine,
            modelVersion: res.modelVersion,
          },
        });
        return id;
      });
      const alertId = await this.alerts.raise({
        severity: 'HIGH',
        kind: 'INSIDER_SCORE',
        message:
          `Insider-threat model flagged the activity of ${u?.name ?? 'a user'} on ${d.day} for review ` +
          `(score ${r.score.toFixed(2)}, threshold ${res.threshold.toFixed(2)})`,
        dedupeKey: `insider:${d.userId}:${d.day}`,
        subjectUserId: d.userId,
        anomalyId,
        org: u?.org ?? null,
        recipientRoles: ['SUPERVISOR', 'SYSTEM_ADMIN'],
        details: { day: d.day, score: r.score, threshold: res.threshold },
      });
      if (alertId) {
        raised++;
        await this.audit.record({
          action: 'anomaly.flag',
          resourceType: 'User',
          resourceId: d.userId,
          result: 'ALLOW',
          reason: `${res.engine}: INSIDER_ACCESS/${INSIDER_RULE(d.day)}`,
        });
      }
    }
    await this.record(by, `scored=${scored.length} flagged=${flagged}`);
    this.log.log(`insider scoring ${from}..${to}: ${scored.length} user-days, ${flagged} flagged`);
    return {
      from,
      to,
      scored: scored.length,
      flagged,
      alertsRaised: raised,
      denyBursts,
      engine: res.engine,
      modelVersion: res.modelVersion,
      threshold: res.threshold,
    };
  }

  /** ≥ 5 DENY within 10 minutes by one user (spec §11.7) in the last hour → HIGH alert. Returns new alerts. */
  async denySweep(now = new Date()): Promise<number> {
    const rows = await this.db.auditEvent.findMany({
      where: {
        result: 'DENY',
        actorUserId: { not: null },
        at: { gte: new Date(now.getTime() - SWEEP_LOOKBACK) },
      },
      select: { actorUserId: true, result: true, at: true, reason: true },
    });
    const bursts = denyBursts(rows);
    if (bursts.length === 0) return 0;
    const users = await this.users(bursts.map((b) => b.userId));
    let n = 0;
    for (const b of bursts) {
      const u = users.get(b.userId);
      const reasons: Record<string, number> = {};
      for (const r of rows)
        if (r.actorUserId === b.userId && r.reason)
          reasons[r.reason] = (reasons[r.reason] ?? 0) + 1;
      const id = await this.alerts.raise({
        severity: 'HIGH',
        kind: 'DENY_BURST',
        message: `${b.count} denied requests within 10 minutes by ${u?.name ?? 'a user'}`,
        dedupeKey: `deny:${b.userId}:${Math.floor(b.start.getTime() / (30 * 60_000))}`,
        subjectUserId: b.userId,
        org: u?.org ?? null,
        details: { count: b.count, start: b.start.toISOString(), reasons },
      });
      if (id) n++;
    }
    return n;
  }

  private async users(ids: string[]) {
    const us = await this.db.user.findMany({
      where: { id: { in: [...new Set(ids)] } },
      select: { id: true, name: true, org: { select: { code: true } } },
    });
    return new Map(us.map((u) => [u.id, { name: u.name, org: u.org.code as OrgCode }]));
  }

  private async record(by: { actor: Actor; meta: Meta } | null, reason: string) {
    await this.audit.record({
      ...(by ? { ...actorFields(by.actor), ...by.meta } : {}),
      action: 'insider.run',
      resourceType: 'InsiderModel',
      result: 'ALLOW',
      reason,
    });
  }
}
