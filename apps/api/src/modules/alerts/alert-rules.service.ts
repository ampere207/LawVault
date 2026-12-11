import {
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import { config } from '../../common/config';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, type Meta } from '../cases/case-access.service';
import { LedgerPort, LedgerRuleError } from '../ledger/ports';
import { AlertsService } from './alerts.service';

const HOUR = 3_600_000;
const CLOSES_TRANSFER = ['TRANSFER_ACCEPTED', 'TRANSFER_REJECTED', 'TRANSFER_CANCELLED'];
/** An anchor batch still retrying after this many attempts is reported, before it is marked FAILED. */
const ANCHOR_STALLED_ATTEMPTS = 10;
const SCAN_LIMIT = 500;

export interface RuleRun {
  approvalsPending: number;
  transfersNotAccepted: number;
  anchorFailures: number;
  ledgerRefusals: number;
  reconcile: { checked: number; diverged: number; unavailable: boolean } | null;
}

/**
 * Time and consistency alert rules (spec §11.7, §11.8 `approval-expiry`/`reconcile-ledger`):
 * - approval pending > ALERT_APPROVAL_PENDING_HOURS (INFO, the requesting org's supervisors);
 * - custody transfer not accepted, rejected or cancelled > ALERT_TRANSFER_UNACCEPTED_HOURS (WARN, the sending org's
 *   supervisors and the case lead);
 * - anchor batch FAILED, or still retrying after many attempts (WARN, supervisors and system admins);
 * - ledger/Postgres divergence (CRITICAL, plus the case lead): a ledger submission the chaincode refused (the
 *   Postgres change has no ledger record), or a registered item whose ledger SHA-256 differs from Postgres or is
 *   missing. An unreachable ledger is an outage and is never reported as divergence.
 * Each condition alerts once (dedupe key). Nothing here changes evidence, custody or ledger state.
 */
@Injectable()
export class AlertRulesService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly log = new Logger(AlertRulesService.name);
  private timers: NodeJS.Timeout[] = [];
  private running: Promise<unknown> = Promise.resolve();
  /** Reconciliation walks registered evidence in id order, a batch per run, and wraps around. */
  private cursor: string | null = null;

  constructor(
    private readonly db: PrismaService,
    private readonly alerts: AlertsService,
    private readonly ledger: LedgerPort,
    private readonly audit: AuditService,
  ) {}

  onApplicationBootstrap() {
    const c = config();
    if (c.ALERT_RULES_INTERVAL > 0)
      this.timers.push(
        setInterval(
          () => void this.serial(() => this.run(new Date(), false)).catch(() => null),
          c.ALERT_RULES_INTERVAL * 1000,
        ),
      );
    if (c.ALERT_RECONCILE_INTERVAL > 0)
      this.timers.push(
        setInterval(
          () => void this.serial(() => this.reconcile()).catch(() => null),
          c.ALERT_RECONCILE_INTERVAL * 1000,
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

  /** Manual run (`POST /admin/alerts/run`): audited as the caller. */
  async runAs(actor: Actor, reconcile: boolean, meta: Meta): Promise<RuleRun> {
    const out = await this.serial(() => this.run(new Date(), reconcile));
    await this.audit.record({
      ...actorFields(actor),
      action: 'alert.rules.run',
      resourceType: 'Alert',
      resourceId: null,
      caseId: null,
      result: 'ALLOW',
      reason:
        `approvals=${out.approvalsPending} transfers=${out.transfersNotAccepted} ` +
        `anchors=${out.anchorFailures} refusals=${out.ledgerRefusals}` +
        (out.reconcile
          ? ` reconciled=${out.reconcile.checked} diverged=${out.reconcile.diverged}`
          : ''),
      ...meta,
    });
    return out;
  }

  /** Applies every time rule as of `now` (tests pass a later instant instead of waiting). */
  async run(now: Date, reconcile: boolean): Promise<RuleRun> {
    const c = config();
    const approvalsPending = await this.approvals(now, c.ALERT_APPROVAL_PENDING_HOURS);
    const transfersNotAccepted = await this.transfers(now, c.ALERT_TRANSFER_UNACCEPTED_HOURS);
    const anchorFailures = await this.anchors();
    const ledgerRefusals = await this.refusals();
    return {
      approvalsPending,
      transfersNotAccepted,
      anchorFailures,
      ledgerRefusals,
      reconcile: reconcile ? await this.reconcile() : null,
    };
  }

  private raised(ids: (string | null)[]) {
    return ids.filter((x) => x !== null).length;
  }

  private async approvals(now: Date, hours: number) {
    const rows = await this.db.approval.findMany({
      where: {
        status: 'PENDING',
        createdAt: { lte: new Date(now.getTime() - hours * HOUR) },
        expiresAt: { gt: now },
      },
      include: { evidence: { select: { code: true } } },
      orderBy: { createdAt: 'asc' },
      take: SCAN_LIMIT,
    });
    const out: (string | null)[] = [];
    for (const a of rows) {
      const waited = Math.floor((now.getTime() - a.createdAt.getTime()) / HOUR);
      out.push(
        await this.alerts.raise({
          severity: 'INFO',
          kind: 'APPROVAL_PENDING',
          message: `${a.evidence.code}: ${a.kind} approval waiting ${waited} h for a decision`,
          dedupeKey: `approval-pending:${a.id}`,
          caseId: a.caseId,
          evidenceId: a.evidenceId,
          org: a.requesterOrg,
          recipientRoles: ['SUPERVISOR'],
          details: {
            approvalId: a.id,
            approvalKind: a.kind,
            waitingHours: waited,
            thresholdHours: hours,
          },
        }),
      );
    }
    return this.raised(out);
  }

  private async transfers(now: Date, hours: number) {
    const initiated = await this.db.custodyEvent.findMany({
      where: {
        type: 'TRANSFER_INITIATED',
        occurredAt: { lte: new Date(now.getTime() - hours * HOUR) },
      },
      orderBy: { occurredAt: 'asc' },
      take: SCAN_LIMIT * 4,
    });
    if (!initiated.length) return 0;
    const evIds = [...new Set(initiated.map((e) => e.evidenceId))];
    const [closes, evs] = await Promise.all([
      this.db.custodyEvent.findMany({
        where: { evidenceId: { in: evIds }, type: { in: CLOSES_TRANSFER }, refSeq: { not: null } },
        select: { evidenceId: true, refSeq: true },
      }),
      this.db.evidence.findMany({
        where: { id: { in: evIds } },
        select: { id: true, code: true, caseId: true },
      }),
    ]);
    const closed = new Set(closes.map((c) => `${c.evidenceId}:${c.refSeq}`));
    const evById = new Map(evs.map((e) => [e.id, e]));
    const out: (string | null)[] = [];
    for (const t of initiated) {
      if (closed.has(`${t.evidenceId}:${t.seq}`)) continue;
      const ev = evById.get(t.evidenceId);
      if (!ev) continue;
      const waited = Math.floor((now.getTime() - t.occurredAt.getTime()) / HOUR);
      out.push(
        await this.alerts.raise({
          severity: 'WARN',
          kind: 'TRANSFER_NOT_ACCEPTED',
          message: `${ev.code}: transfer #${t.seq} to ${t.toOrg ?? 'an unnamed org'} not accepted after ${waited} h`,
          dedupeKey: `transfer-unaccepted:${t.evidenceId}:${t.seq}`,
          caseId: ev.caseId,
          evidenceId: ev.id,
          org: t.fromOrg ?? t.actorOrg,
          recipientRoles: ['SUPERVISOR'],
          notifyCaseLead: true,
          details: { seq: t.seq, toOrg: t.toOrg, waitingHours: waited, thresholdHours: hours },
        }),
      );
    }
    return this.raised(out);
  }

  private async anchors() {
    const rows = await this.db.anchor.findMany({
      where: {
        OR: [
          { status: 'FAILED' },
          {
            status: { in: ['PENDING', 'SUBMITTED', 'CONFIRMED', 'RECORDING'] },
            attempts: { gte: ANCHOR_STALLED_ATTEMPTS },
          },
        ],
      },
      take: SCAN_LIMIT,
    });
    const out: (string | null)[] = [];
    for (const a of rows) {
      const failed = a.status === 'FAILED';
      out.push(
        await this.alerts.raise({
          severity: 'WARN',
          kind: 'ANCHOR_FAILED',
          message: failed
            ? `Anchor batch ${a.batchId} (${a.network}) failed; its events are on Fabric but not anchored publicly`
            : `Anchor batch ${a.batchId} (${a.network}) still ${a.status} after ${a.attempts} attempts`,
          dedupeKey: failed ? `anchor-failed:${a.id}` : `anchor-stalled:${a.id}`,
          recipientRoles: ['SUPERVISOR', 'SYSTEM_ADMIN'],
          details: {
            anchorId: a.id,
            batchId: a.batchId,
            network: a.network,
            status: a.status,
            attempts: a.attempts,
          },
        }),
      );
    }
    return this.raised(out);
  }

  private async refusals() {
    const rows = await this.db.ledgerOutbox.findMany({
      where: { state: 'FAILED' },
      orderBy: { createdAt: 'asc' },
      take: SCAN_LIMIT,
    });
    const out: (string | null)[] = [];
    for (const r of rows) {
      // lastError is "CODE: message"; only the code is kept (the message may quote payload fields).
      const code = (r.lastError ?? 'UNKNOWN').split(':')[0]?.trim() || 'UNKNOWN';
      out.push(
        await this.alerts.raise({
          severity: 'CRITICAL',
          kind: 'LEDGER_DIVERGENCE',
          message: `The ledger refused ${r.fn} (${code}): Postgres holds a change with no ledger record`,
          dedupeKey: `outbox-failed:${r.id}`,
          evidenceId: r.evidenceId,
          org: null,
          recipientRoles: ['SUPERVISOR', 'SYSTEM_ADMIN'],
          notifyCaseLead: !!r.evidenceId,
          details: { outboxId: r.id, fn: r.fn, code, org: r.org },
        }),
      );
    }
    return this.raised(out);
  }

  /** Compares one batch of registered evidence with the ledger record (`reconcile-ledger`, spec §11.8). */
  async reconcile(limit = config().ALERT_RECONCILE_BATCH) {
    const batch = await this.db.evidence.findMany({
      where: { registeredTxId: { not: null }, ...(this.cursor ? { id: { gt: this.cursor } } : {}) },
      orderBy: { id: 'asc' },
      take: limit,
      select: { id: true, code: true, caseId: true, sha256: true },
    });
    let checked = 0;
    let diverged = 0;
    for (const ev of batch) {
      let ledgerSha: string | null;
      try {
        const rec = JSON.parse(await this.ledger.evaluate('POLICE', 'GetEvidence', ev.id)) as {
          sha256?: string;
        };
        ledgerSha = rec.sha256 ?? null;
      } catch (e) {
        if (e instanceof LedgerRuleError && e.code === 'NOT_FOUND') ledgerSha = null;
        else {
          // Outage, not divergence: stop here and resume from this item next time.
          this.log.warn(`reconcile paused: ledger unavailable (${(e as Error).name})`);
          return { checked, diverged, unavailable: true };
        }
      }
      checked++;
      this.cursor = ev.id;
      if (ledgerSha === ev.sha256) continue;
      diverged++;
      await this.alerts.raise({
        severity: 'CRITICAL',
        kind: 'LEDGER_DIVERGENCE',
        message: ledgerSha
          ? `${ev.code}: the SHA-256 in Postgres differs from the ledger record; trust the ledger value, escalate`
          : `${ev.code}: marked registered in Postgres but no ledger record was found; escalate`,
        dedupeKey: `ledger-divergence:${ev.id}:${ev.sha256}:${ledgerSha ?? 'none'}`,
        caseId: ev.caseId,
        evidenceId: ev.id,
        org: null,
        recipientRoles: ['SUPERVISOR', 'SYSTEM_ADMIN'],
        notifyCaseLead: true,
        details: { field: 'sha256', ledgerRecord: ledgerSha ? 'DIFFERS' : 'MISSING' },
      });
    }
    if (batch.length < limit) this.cursor = null;
    return { checked, diverged, unavailable: false };
  }
}
