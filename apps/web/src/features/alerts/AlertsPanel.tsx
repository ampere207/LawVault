import {
  getListAlertsQueryKey,
  useAckAlert,
  useListAlerts,
  useReviewAnomaly,
  useRunAlertRules,
  useRunInsiderScoring,
  type Alert,
  type AlertKind,
  type AlertSeverity,
  type Anomaly,
  type ListAlertsStatus,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Link } from '@tanstack/react-router';
import { useId, useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { TruthTag } from '@/components/ds/TruthTag';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { cn } from '@/lib/cn';
import { formatInstant } from '@/lib/format';

export const ALERT_KIND_LABEL: Record<AlertKind, string> = {
  INSIDER_SCORE: 'Unusual access pattern',
  DENY_BURST: 'Repeated denied requests',
  INTEGRITY_MISMATCH: 'Hash mismatch',
  OBJECT_MISSING: 'Stored copy missing',
  STORAGE_UNAVAILABLE: 'Storage not answering',
  APPROVAL_PENDING: 'Approval waiting',
  TRANSFER_NOT_ACCEPTED: 'Transfer not accepted',
  ANCHOR_FAILED: 'Public anchor failed',
  LEDGER_DIVERGENCE: 'Ledger and database disagree',
  MALWARE_DETECTED: 'Malware scanner flagged an upload',
};

const SEVERITY: Record<AlertSeverity, { label: string; className: string }> = {
  CRITICAL: {
    label: 'Critical',
    className: 'border-state-mismatch bg-state-mismatch/15 text-text-primary',
  },
  HIGH: { label: 'High', className: 'border-state-mismatch/70 text-text-primary' },
  WARN: { label: 'Warning', className: 'border-state-pending text-text-primary' },
  INFO: { label: 'Info', className: 'border-line-strong text-text-secondary' },
};

const FILTERS: Array<[ListAlertsStatus, string]> = [
  ['open', 'Open'],
  ['acked', 'Acknowledged'],
  ['all', 'All'],
];

export function SeverityChip({ severity }: { severity: AlertSeverity }) {
  const s = SEVERITY[severity];
  return (
    <span
      className={cn(
        'inline-flex items-center rounded-full border px-2.5 py-0.5 text-caption font-semibold uppercase tracking-wide',
        s.className,
      )}
    >
      {s.label}
    </span>
  );
}

/**
 * Alerts inbox (spec §11.7) for supervisors and system admins, and for case leads (only the integrity, custody and
 * divergence alerts of their cases). Storage outage, missing copy and hash mismatch are separate kinds; insider-threat alerts carry the model's reasons and are reviewed by a supervisor other than the
 * person flagged. Nothing here says anyone did anything wrong. Polls every 30 s (no WebSocket yet).
 */
export function AlertsPanel({ canRun, canReview }: { canRun: boolean; canReview: boolean }) {
  const [status, setStatus] = useState<ListAlertsStatus>('open');
  const list = useListAlerts(
    { status, limit: 100 },
    { query: { refetchInterval: 30_000, retry: false } },
  );
  const queryClient = useQueryClient();
  const refresh = () => void queryClient.invalidateQueries({ queryKey: getListAlertsQueryKey() });
  const run = useRunInsiderScoring();
  const rules = useRunAlertRules();
  const [runMsg, setRunMsg] = useState<string | null>(null);

  async function checkNow() {
    setRunMsg(null);
    try {
      const r = await rules.mutateAsync({ data: { reconcile: true } });
      const raised =
        r.approvalsPending + r.transfersNotAccepted + r.anchorFailures + r.ledgerRefusals;
      const rec = r.reconcile
        ? r.reconcile.unavailable
          ? ' The ledger did not answer, so the comparison paused (an outage, not a mismatch).'
          : ` Compared ${r.reconcile.checked} item(s) with the ledger: ${r.reconcile.diverged} differ.`
        : '';
      setRunMsg(`Checks done: ${raised} new alert(s).${rec}`);
      refresh();
    } catch (e) {
      setRunMsg(errorMessage(e));
    }
  }

  async function runNow() {
    setRunMsg(null);
    try {
      const r = await run.mutateAsync({ data: { days: 1 } });
      setRunMsg(
        `Scored ${r.scored} user-day(s) for ${r.to}: ${r.flagged} flagged for review, ` +
          `${r.alertsRaised + r.denyBursts} new alert(s). Model ${r.modelVersion}.`,
      );
      refresh();
    } catch (e) {
      setRunMsg(errorMessage(e));
    }
  }

  return (
    <section aria-label="Alerts" className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div role="tablist" aria-label="Alert status" className="flex gap-2">
          {FILTERS.map(([s, label]) => (
            <Button
              key={s}
              role="tab"
              aria-selected={status === s}
              variant={status === s ? 'primary' : 'secondary'}
              size="sm"
              onClick={() => setStatus(s)}
            >
              {label}
              {s === 'open' && list.data && ` (${list.data.counts.open})`}
            </Button>
          ))}
        </div>
        {canRun && (
          <div className="flex flex-wrap gap-2">
            <Button
              size="sm"
              variant="secondary"
              disabled={rules.isPending}
              onClick={() => void checkNow()}
            >
              {rules.isPending ? 'Checking…' : 'Run checks now'}
            </Button>
            <Button
              size="sm"
              variant="secondary"
              disabled={run.isPending}
              onClick={() => void runNow()}
            >
              {run.isPending ? 'Scoring…' : 'Run access scoring now'}
            </Button>
          </div>
        )}
      </div>
      {runMsg && (
        <p role="status" className="text-body-s text-text-secondary">
          {runMsg}
        </p>
      )}
      {list.isPending ? (
        <Loading label="Loading alerts" rows={3} />
      ) : list.isError ? (
        <ProblemState error={list.error} what="alerts" onRetry={() => void list.refetch()} />
      ) : list.data.items.length === 0 ? (
        <EmptyState
          title={status === 'acked' ? 'Nothing acknowledged yet' : 'No open alerts'}
          body={
            status === 'acked'
              ? 'Acknowledged alerts stay here with who acknowledged them and when.'
              : 'Integrity failures, storage problems, stalled approvals and transfers, ledger mismatches and unusual access patterns appear here.'
          }
        />
      ) : (
        <ul className="flex flex-col gap-3">
          {list.data.items.map((a) => (
            <li key={a.id}>
              <AlertCard a={a} canReview={canReview} onChanged={refresh} />
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

function AlertCard({
  a,
  canReview,
  onChanged,
}: {
  a: Alert;
  canReview: boolean;
  onChanged: () => void;
}) {
  const ack = useAckAlert();
  const [error, setError] = useState<string | null>(null);

  // No optimistic update: the card changes only after the server recorded the acknowledgement.
  async function acknowledge() {
    setError(null);
    try {
      await ack.mutateAsync({ id: a.id, data: {} });
      onChanged();
    } catch (e) {
      setError(errorMessage(e));
    }
  }

  return (
    <article
      aria-label={`${SEVERITY[a.severity].label}: ${ALERT_KIND_LABEL[a.kind]}`}
      className={cn(
        'raised flex flex-col gap-3 rounded-card border p-4',
        a.severity === 'CRITICAL' ? 'border-state-mismatch' : 'border-line-subtle',
      )}
    >
      <header className="flex flex-wrap items-center gap-3">
        <SeverityChip severity={a.severity} />
        <span className="text-body font-medium">{ALERT_KIND_LABEL[a.kind]}</span>
        <span className="text-caption text-text-secondary">{formatInstant(a.createdAt)}</span>
      </header>
      <p className="text-body">{a.message}</p>
      <div className="flex flex-wrap gap-x-4 gap-y-1 text-body-s text-text-secondary">
        {a.subject && <span>User: {a.subject.name}</span>}
        {a.evidenceId && (
          <Link
            to="/evidence/$evidenceId"
            params={{ evidenceId: a.evidenceId }}
            className="font-medium text-text-primary underline-offset-2 hover:underline"
          >
            {a.evidenceCode ?? 'Open evidence'}
          </Link>
        )}
      </div>
      {a.anomaly && <InsiderFlag f={a.anomaly} canReview={canReview} onReviewed={onChanged} />}
      <footer className="flex flex-wrap items-center gap-3 border-t border-line-subtle pt-3">
        {a.ackAt ? (
          <p className="text-body-s text-text-secondary">
            Acknowledged by {a.ackBy ?? 'unknown'} on {formatInstant(a.ackAt)}
            {a.ackNote && ` — “${a.ackNote}”`}
          </p>
        ) : (
          <>
            <Button
              size="sm"
              variant="secondary"
              disabled={ack.isPending}
              onClick={() => void acknowledge()}
            >
              {ack.isPending ? 'Saving…' : 'Acknowledge'}
            </Button>
            {a.anomaly && (
              <span className="text-caption text-text-tertiary">
                Acknowledging does not review the flag.
              </span>
            )}
          </>
        )}
        {error && (
          <p role="alert" className="text-body-s text-state-mismatch">
            {error}
          </p>
        )}
      </footer>
    </article>
  );
}

interface Reason {
  feature: string;
  label: string;
  value: number;
  typical: number;
}

const REVIEW_LABEL: Record<Anomaly['status'], string> = {
  OPEN: 'Flagged for review',
  ESCALATED: 'Escalated for follow-up',
  DISMISSED: 'Dismissed — explained',
  CONFIRMED: 'Concern confirmed by reviewer',
};

/** An insider-threat flag: the model's reasons (value vs typical), its limits, and the review workflow. */
function InsiderFlag({
  f,
  canReview,
  onReviewed,
}: {
  f: Anomaly;
  canReview: boolean;
  onReviewed: () => void;
}) {
  const review = useReviewAnomaly();
  const [note, setNote] = useState('');
  const [error, setError] = useState<string | null>(null);
  const noteId = useId();
  const reasons = (Array.isArray(f.details['reasons']) ? f.details['reasons'] : []) as Reason[];
  const threshold = typeof f.details['threshold'] === 'number' ? f.details['threshold'] : null;
  const open = f.status === 'OPEN' || f.status === 'ESCALATED';

  async function decide(decision: 'DISMISS' | 'ESCALATE' | 'CONFIRM') {
    setError(null);
    if (note.trim().length < 3) {
      setError('Add a short note explaining the decision.');
      return;
    }
    try {
      await review.mutateAsync({ id: f.id, data: { decision, note: note.trim() } });
      setNote('');
      onReviewed();
    } catch (e) {
      setError(errorMessage(e));
    }
  }

  return (
    <div className="flex flex-col gap-3 rounded-input border border-dashed border-truth-suggested/70 p-3">
      <div className="flex flex-wrap items-center gap-3">
        <TruthTag
          level={
            f.status === 'CONFIRMED'
              ? 'confirmed'
              : f.status === 'DISMISSED'
                ? 'rejected'
                : 'suggested'
          }
          label={REVIEW_LABEL[f.status]}
        />
        <span className="text-body-s text-text-secondary">
          score {f.score.toFixed(2)}
          {threshold !== null && ` (threshold ${threshold.toFixed(2)})`}
        </span>
      </div>
      {reasons.length > 0 && (
        <table className="w-full text-body-s">
          <caption className="mb-1 text-left text-text-secondary">
            Why this day stood out (compared one at a time with the normal range)
          </caption>
          <thead>
            <tr className="text-left text-caption text-text-tertiary">
              <th className="py-1 font-normal">Activity</th>
              <th className="py-1 text-right font-normal">This day</th>
              <th className="py-1 text-right font-normal">Typical up to</th>
            </tr>
          </thead>
          <tbody>
            {reasons.map((r) => (
              <tr key={r.feature} className="border-t border-line-subtle">
                <td className="py-1">{r.label}</td>
                <td className="py-1 text-right font-mono">{r.value}</td>
                <td className="py-1 text-right font-mono text-text-secondary">{r.typical}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
      <p className="text-caption text-text-tertiary">
        {f.engine} · {f.modelVersion}. Limits: {f.limitations}
      </p>
      {open && canReview ? (
        <div className="flex flex-col gap-2">
          <label htmlFor={noteId} className="flex flex-col gap-1 text-body-s">
            <span className="text-text-secondary">Review note (required)</span>
            <input
              id={noteId}
              value={note}
              maxLength={1000}
              onChange={(e) => setNote(e.target.value)}
              className="h-10 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
            />
          </label>
          <div className="flex flex-wrap gap-2">
            <Button
              size="sm"
              variant="secondary"
              disabled={review.isPending}
              onClick={() => void decide('DISMISS')}
            >
              Dismiss — explained
            </Button>
            {f.status === 'OPEN' && (
              <Button
                size="sm"
                variant="secondary"
                disabled={review.isPending}
                onClick={() => void decide('ESCALATE')}
              >
                Escalate for follow-up
              </Button>
            )}
            <Button
              size="sm"
              variant="danger"
              disabled={review.isPending}
              onClick={() => void decide('CONFIRM')}
            >
              Confirm concern
            </Button>
          </div>
          {error && (
            <p role="alert" className="text-body-s text-state-mismatch">
              {error}
            </p>
          )}
        </div>
      ) : (
        !open && (
          <p className="text-body-s text-text-secondary">
            {REVIEW_LABEL[f.status]} by {f.reviewedBy ?? 'unknown'}
            {f.reviewedAt && ` on ${formatInstant(f.reviewedAt)}`}
            {f.reviewNote && ` — “${f.reviewNote}”`}
          </p>
        )
      )}
      {open && !canReview && (
        <p className="text-caption text-text-tertiary">
          A supervisor other than the person flagged reviews this.
        </p>
      )}
    </div>
  );
}

/** Home dashboard summary: the three newest open alerts. */
export function HomeAlerts({ enabled }: { enabled: boolean }) {
  const q = useListAlerts(
    { status: 'open', limit: 3 },
    { query: { enabled, refetchInterval: 30_000, retry: false } },
  );
  const msg = (text: string) => <p className="px-5 py-6 text-body-s text-text-secondary">{text}</p>;
  if (!enabled) return msg('Alerts go to supervisors, system administrators and case leads.');
  if (q.isPending) return <Loading label="Loading alerts" rows={2} />;
  if (q.isError) return msg('Alerts could not be loaded.');
  if (q.data.items.length === 0) return msg('No open alerts.');
  return (
    <ul className="flex flex-col divide-y divide-line-subtle">
      {q.data.items.map((a) => (
        <li key={a.id} className="flex flex-col gap-1 px-5 py-3">
          <span className="flex items-center gap-2">
            <SeverityChip severity={a.severity} />
            <span className="text-body-s font-medium">{ALERT_KIND_LABEL[a.kind]}</span>
          </span>
          <span className="text-body-s text-text-secondary">{a.message}</span>
        </li>
      ))}
      <li className="px-5 py-3">
        <Link to="/alerts" className="text-body-s font-medium underline-offset-2 hover:underline">
          All alerts ({q.data.counts.open} open)
        </Link>
      </li>
    </ul>
  );
}

/** Top-bar bell: open alert count for supervisors, admins and case leads, polled every 30 s. */
export function AlertsBellCount({ enabled }: { enabled: boolean }) {
  const q = useListAlerts(
    { status: 'open', limit: 1 },
    { query: { enabled, refetchInterval: 30_000, retry: false } },
  );
  if (!enabled || !q.data || q.data.counts.open === 0) return null;
  const high = q.data.counts.openHigh > 0;
  return (
    <span
      aria-hidden
      className={cn(
        'absolute -right-1 -top-1 flex h-5 min-w-5 items-center justify-center rounded-full px-1 text-caption font-bold',
        high ? 'bg-state-mismatch text-bg-base' : 'bg-state-pending text-bg-base',
      )}
    >
      {q.data.counts.open > 99 ? '99+' : q.data.counts.open}
    </span>
  );
}
