import {
  getListCaseAnomaliesQueryKey,
  useListCaseAnomalies,
  useReviewAnomaly,
  type Anomaly,
  type AnomalyKind,
  type ListCaseAnomaliesStatus,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Link } from '@tanstack/react-router';
import { useId, useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { TruthTag } from '@/components/ds/TruthTag';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { formatInstant } from '@/lib/format';

export const KIND_LABEL: Record<AnomalyKind, string> = {
  ELA_SUSPECT: 'Compression inconsistency (ELA)',
  METADATA_INCONSISTENT: 'Metadata inconsistency',
  DEEPFAKE_SUSPECT: 'Synthetic-media screening',
  FORMAT_CHANGE: 'Format change',
  LOCATION_TIME_CONFLICT: 'Location conflict',
  INSIDER_ACCESS: 'Unusual access',
};

const STATUS_LABEL: Record<Anomaly['status'], string> = {
  OPEN: 'Flagged for review',
  ESCALATED: 'Escalated to an expert',
  DISMISSED: 'Dismissed',
  CONFIRMED: 'Inconsistency confirmed',
};

const FILTERS: Array<[ListCaseAnomaliesStatus, string]> = [
  ['open', 'Open'],
  ['reviewed', 'Reviewed'],
  ['all', 'All'],
];

/**
 * Tamper screening flags (spec §13.6). Every flag is a prompt to look, labelled "flagged for review" with the
 * rule set or model and its version; nothing here blocks the evidence or says it was altered.
 */
export function AnomaliesPanel({ caseId, evidenceId }: { caseId: string; evidenceId?: string }) {
  const [status, setStatus] = useState<ListCaseAnomaliesStatus>('open');
  const list = useListCaseAnomalies(caseId, {
    status,
    limit: 100,
    ...(evidenceId ? { evidenceId } : {}),
  });
  const queryClient = useQueryClient();
  const refresh = () =>
    void queryClient.invalidateQueries({ queryKey: getListCaseAnomaliesQueryKey(caseId) });

  return (
    <section aria-label="Screening flags" className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div role="tablist" aria-label="Flag status" className="flex gap-2">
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
              {list.data && s !== 'all' && ` (${list.data.counts[s]})`}
            </Button>
          ))}
        </div>
      </div>
      <p className="text-body-s text-text-secondary">
        Automatic screening of metadata and compression. A flag is a reason to look closer — not a
        finding that anything was altered. Registration is never blocked by a flag.
      </p>
      {list.isPending ? (
        <Loading label="Loading screening flags" rows={2} />
      ) : list.isError ? (
        <ProblemState
          error={list.error}
          what="screening flags"
          onRetry={() => void list.refetch()}
        />
      ) : list.data.items.length === 0 ? (
        <EmptyState
          title={status === 'reviewed' ? 'Nothing reviewed yet' : 'Nothing flagged'}
          body={
            status === 'reviewed'
              ? 'Dismissed and confirmed flags appear here.'
              : 'Screening runs after each item is analysed. No inconsistencies were flagged.'
          }
        />
      ) : (
        <ul className="flex flex-col gap-3">
          {list.data.items.map((a) => (
            <li key={a.id}>
              <AnomalyCard a={a} showEvidence={!evidenceId} onReviewed={refresh} />
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

function AnomalyCard({
  a,
  showEvidence,
  onReviewed,
}: {
  a: Anomaly;
  showEvidence: boolean;
  onReviewed: () => void;
}) {
  const review = useReviewAnomaly();
  const [note, setNote] = useState('');
  const [error, setError] = useState<string | null>(null);
  const noteId = useId();
  const open = a.status === 'OPEN' || a.status === 'ESCALATED';

  // No optimistic update: the card changes only after the server has recorded the decision.
  async function decide(decision: 'DISMISS' | 'ESCALATE' | 'CONFIRM') {
    setError(null);
    if (note.trim().length < 3) {
      setError('Add a short note explaining the decision.');
      return;
    }
    try {
      await review.mutateAsync({ id: a.id, data: { decision, note: note.trim() } });
      setNote('');
      onReviewed();
    } catch (e) {
      setError(errorMessage(e));
    }
  }

  const details = Object.entries(a.details).filter(([, v]) => v !== null && v !== undefined);

  return (
    <article
      aria-label={`${KIND_LABEL[a.kind]}: ${a.summary}`}
      className="raised flex flex-col gap-3 rounded-card border border-line-subtle p-4"
    >
      <header className="flex flex-wrap items-center gap-3">
        <TruthTag
          level={
            a.status === 'CONFIRMED'
              ? 'confirmed'
              : a.status === 'DISMISSED'
                ? 'rejected'
                : 'suggested'
          }
          label={STATUS_LABEL[a.status]}
        />
        <span className="text-body font-medium">{KIND_LABEL[a.kind]}</span>
        <span className="text-body-s text-text-secondary">
          signal strength {a.score.toFixed(2)}
        </span>
      </header>
      {showEvidence && a.evidence && (
        <Link
          to="/evidence/$evidenceId"
          params={{ evidenceId: a.evidence.id }}
          className="self-start text-body-s font-medium text-text-primary underline-offset-2 hover:underline"
        >
          {a.evidence.code} — {a.evidence.title}
        </Link>
      )}
      <p className="text-body">{a.summary}</p>
      {details.length > 0 && (
        <details className="text-body-s">
          <summary className="cursor-pointer text-text-secondary">What was compared</summary>
          <dl className="mt-2 grid grid-cols-[auto_1fr] gap-x-3 gap-y-1">
            {details.map(([k, v]) => (
              <div key={k} className="contents">
                <dt className="text-text-secondary">{k}</dt>
                <dd className="font-mono text-caption break-all">
                  {typeof v === 'string' ? v : JSON.stringify(v)}
                </dd>
              </div>
            ))}
          </dl>
        </details>
      )}
      <p className="text-caption text-text-secondary">
        Flagged for review by {a.engine} ({a.rule}, {a.modelVersion}). Limits: {a.limitations}
      </p>

      {open ? (
        <div className="flex flex-col gap-3 border-t border-line-subtle pt-3">
          {a.status === 'ESCALATED' && a.reviewNote && (
            <p className="text-body-s text-text-secondary">
              Escalated by {a.reviewedBy ?? 'unknown'}
              {a.reviewedAt && ` on ${formatInstant(a.reviewedAt)}`} — “{a.reviewNote}”
            </p>
          )}
          <label htmlFor={noteId} className="flex flex-col gap-1 text-body-s">
            <span className="text-text-secondary">Note (required)</span>
            <input
              id={noteId}
              value={note}
              maxLength={1000}
              onChange={(e) => setNote(e.target.value)}
              className="h-10 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
            />
          </label>
          <div className="flex flex-wrap items-center gap-2">
            <Button
              size="sm"
              variant="secondary"
              disabled={review.isPending}
              onClick={() => void decide('DISMISS')}
            >
              Dismiss — explained
            </Button>
            {a.status === 'OPEN' && (
              <Button
                size="sm"
                variant="secondary"
                disabled={review.isPending}
                onClick={() => void decide('ESCALATE')}
              >
                Escalate to an expert
              </Button>
            )}
            <Button
              size="sm"
              variant="danger"
              disabled={review.isPending}
              onClick={() => void decide('CONFIRM')}
            >
              Confirm inconsistency
            </Button>
            {review.isPending && (
              <span role="status" className="text-body-s text-text-secondary">
                Saving…
              </span>
            )}
          </div>
          {error && (
            <p role="alert" className="text-body-s text-state-mismatch">
              {error}
            </p>
          )}
        </div>
      ) : (
        <p className="border-t border-line-subtle pt-3 text-body-s text-text-secondary">
          {STATUS_LABEL[a.status]} by {a.reviewedBy ?? 'unknown'}
          {a.reviewedAt && ` on ${formatInstant(a.reviewedAt)}`}
          {a.reviewNote && ` — “${a.reviewNote}”`}
        </p>
      )}
    </article>
  );
}
