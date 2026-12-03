import {
  getListCaseCorrelationsQueryKey,
  useListCaseCorrelations,
  useRescoreCaseCorrelations,
  useReviewCorrelation,
  type CorrelationItem,
  type CorrelationQueue,
  type CorrelationRelation,
  type CorrelationSuggestion,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Link } from '@tanstack/react-router';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { TruthTag } from '@/components/ds/TruthTag';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { formatInstant } from '@/lib/format';

export const RELATION_LABEL: Record<CorrelationRelation, string> = {
  DUPLICATE: 'Duplicate',
  RELATED: 'Related',
  SUPPLEMENTARY: 'Supplementary',
  UNRELATED: 'Unrelated',
};

const QUEUES: Array<[CorrelationQueue, string, string]> = [
  ['suggested', 'Suggested links', 'Links the model proposes, most confident first.'],
  [
    'uncertain',
    'Help the model',
    'Pairs the model is least sure about. Your decisions become labels for the next (manual) retrain.',
  ],
  ['reviewed', 'Reviewed', 'Pairs a person has decided.'],
];

const pct = (v: number) => `${Math.round(v * 100)}%`;

/** Learned correlation review (spec §13.4 C): suggestions with reasons, pair compare, confirm / reject. */
export function CorrelationPanel({ caseId }: { caseId: string }) {
  const [queue, setQueue] = useState<CorrelationQueue>('suggested');
  const list = useListCaseCorrelations(caseId, { queue, limit: 50 });
  const queryClient = useQueryClient();
  const rescore = useRescoreCaseCorrelations();
  const [note, setNote] = useState<string | null>(null);

  async function requestRescore() {
    setNote(null);
    try {
      await rescore.mutateAsync({ id: caseId });
      setNote('Re-scoring requested. New suggestions appear when the AI worker has finished.');
    } catch (e) {
      setNote(errorMessage(e));
    }
  }

  return (
    <section aria-label="Correlations" className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div role="tablist" aria-label="Review queues" className="flex gap-2">
          {QUEUES.map(([q, label]) => (
            <Button
              key={q}
              role="tab"
              aria-selected={queue === q}
              variant={queue === q ? 'primary' : 'secondary'}
              size="sm"
              onClick={() => setQueue(q)}
            >
              {label}
              {list.data && ` (${list.data.counts[q]})`}
            </Button>
          ))}
        </div>
        <div className="flex items-center gap-3 text-body-s text-text-secondary">
          {list.data?.modelVersion && <span>Model {list.data.modelVersion}</span>}
          <Button
            variant="secondary"
            size="sm"
            disabled={rescore.isPending}
            onClick={() => void requestRescore()}
          >
            {rescore.isPending ? 'Requesting…' : 'Re-score case'}
          </Button>
        </div>
      </div>
      <p className="text-body-s text-text-secondary">{QUEUES.find(([q]) => q === queue)?.[2]}</p>
      {note && (
        <p role="status" className="text-body-s text-text-secondary">
          {note}
        </p>
      )}
      {list.isPending ? (
        <Loading label="Loading correlations" rows={3} />
      ) : list.isError ? (
        <ProblemState
          error={list.error}
          what="this case’s correlations"
          onRetry={() => void list.refetch()}
        />
      ) : list.data.items.length === 0 ? (
        <EmptyState
          title={queue === 'reviewed' ? 'Nothing reviewed yet' : 'No suggestions yet'}
          body={
            queue === 'reviewed'
              ? 'Confirmed, rejected and inconclusive pairs appear here.'
              : 'Suggestions appear after evidence is analysed. Add at least two items, or re-score the case.'
          }
        />
      ) : (
        <ul className="flex flex-col gap-4">
          {list.data.items.map((s) => (
            <li key={s.id}>
              <PairCard
                s={s}
                onReviewed={() =>
                  void queryClient.invalidateQueries({
                    queryKey: getListCaseCorrelationsQueryKey(caseId),
                  })
                }
              />
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

function PairCard({ s, onReviewed }: { s: CorrelationSuggestion; onReviewed: () => void }) {
  const review = useReviewCorrelation();
  const [corrected, setCorrected] = useState<CorrelationRelation>('UNRELATED');
  const [note, setNote] = useState('');
  const [error, setError] = useState<string | null>(null);
  const open = s.status === 'SUGGESTED';

  // No optimistic update: the card changes only after the server has recorded the decision.
  async function decide(decision: 'CONFIRM' | 'REJECT' | 'INCONCLUSIVE') {
    setError(null);
    try {
      await review.mutateAsync({
        id: s.id,
        data: {
          decision,
          ...(decision === 'REJECT' ? { correctedRelation: corrected } : {}),
          ...(note.trim() ? { note: note.trim() } : {}),
        },
      });
      onReviewed();
    } catch (e) {
      setError(errorMessage(e));
    }
  }

  return (
    <article
      aria-label={`${s.a.code} and ${s.b.code}`}
      className="raised flex flex-col gap-4 rounded-card border border-line-subtle p-4"
    >
      <header className="flex flex-wrap items-center gap-3">
        <TruthTag
          level={
            s.status === 'CONFIRMED'
              ? 'confirmed'
              : s.status === 'REJECTED'
                ? 'rejected'
                : 'suggested'
          }
          label={
            s.status === 'SUGGESTED'
              ? `Suggested: ${RELATION_LABEL[s.relation]} (${s.confidence.toFixed(2)})`
              : s.status === 'INCONCLUSIVE'
                ? 'Inconclusive'
                : `${s.status === 'CONFIRMED' ? 'Confirmed' : 'Rejected'}: ${
                    s.reviewLabel ? RELATION_LABEL[s.reviewLabel] : '—'
                  }`
          }
        />
        <span className="text-body-s text-text-secondary">
          {(['DUPLICATE', 'RELATED', 'SUPPLEMENTARY', 'UNRELATED'] as const)
            .map((r) => `${RELATION_LABEL[r]} ${pct(s.probs[r] ?? 0)}`)
            .join(' · ')}
        </span>
      </header>

      <div className="grid gap-4 md:grid-cols-2">
        <ItemFacts item={s.a} other={s.b} />
        <ItemFacts item={s.b} other={s.a} />
      </div>

      <div>
        <h4 className="text-caption text-text-secondary">Why the model suggests this</h4>
        {s.reasons.length === 0 ? (
          <p className="text-body-s text-text-secondary">No single signal stands out.</p>
        ) : (
          <ul className="mt-1 flex flex-col gap-1 text-body-s">
            {s.reasons.map((r) => (
              <li key={r.feature + r.text} className="flex items-baseline gap-2">
                <span
                  aria-hidden
                  className={r.weight >= 0 ? 'text-state-verified' : 'text-text-tertiary'}
                >
                  {r.weight >= 0 ? '▲' : '▼'}
                </span>
                <span>{r.label}</span>
              </li>
            ))}
          </ul>
        )}
        <p className="mt-2 text-caption text-text-tertiary">
          Machine suggestion ({s.engine}, {s.modelVersion}) — not proof. Check both items before
          confirming.
        </p>
      </div>

      {open ? (
        <div className="flex flex-col gap-3 border-t border-line-subtle pt-3">
          <label htmlFor={`note-${s.id}`} className="flex flex-col gap-1 text-body-s">
            <span className="text-text-secondary">Note (optional)</span>
            <input
              id={`note-${s.id}`}
              value={note}
              maxLength={1000}
              onChange={(e) => setNote(e.target.value)}
              className="h-10 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
            />
          </label>
          <div className="flex flex-wrap items-center gap-2">
            <Button size="sm" disabled={review.isPending} onClick={() => void decide('CONFIRM')}>
              Confirm {RELATION_LABEL[s.relation]}
            </Button>
            <span className="inline-flex items-center gap-2">
              <Button
                size="sm"
                variant="danger"
                disabled={review.isPending}
                onClick={() => void decide('REJECT')}
              >
                Reject — it is
              </Button>
              <select
                aria-label="Relation instead"
                value={corrected}
                onChange={(e) => setCorrected(e.target.value as CorrelationRelation)}
                className="h-9 rounded-input border border-line-strong bg-bg-sunken px-2 text-body-s"
              >
                {(Object.keys(RELATION_LABEL) as CorrelationRelation[])
                  .filter((r) => r !== s.relation)
                  .map((r) => (
                    <option key={r} value={r}>
                      {RELATION_LABEL[r]}
                    </option>
                  ))}
              </select>
            </span>
            <Button
              size="sm"
              variant="ghost"
              disabled={review.isPending}
              onClick={() => void decide('INCONCLUSIVE')}
            >
              Can’t tell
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
          Reviewed by {s.reviewedBy ?? 'unknown'}
          {s.reviewedAt && ` on ${formatInstant(s.reviewedAt)}`}
          {s.reviewNote && ` — “${s.reviewNote}”`}
        </p>
      )}
    </article>
  );
}

function ItemFacts({ item, other }: { item: CorrelationItem; other: CorrelationItem }) {
  const same = (a: unknown, b: unknown) => a != null && a === b;
  return (
    <div className="flex flex-col gap-2 rounded-input border border-line-subtle p-3">
      <Link
        to="/evidence/$evidenceId"
        params={{ evidenceId: item.id }}
        className="text-body font-medium text-text-primary underline-offset-2 hover:underline"
      >
        {item.code}
      </Link>
      <span className="text-body-s text-text-secondary">{item.title}</span>
      <dl className="grid grid-cols-[auto_1fr] gap-x-3 gap-y-1 text-body-s">
        <dt className="text-text-secondary">Type</dt>
        <dd>{item.mediaType.toLowerCase()}</dd>
        <dt className="text-text-secondary">Captured</dt>
        <dd>{item.capturedAt ? formatInstant(item.capturedAt) : <Missing />}</dd>
        <dt className="text-text-secondary">Location</dt>
        <dd>
          {item.lat != null && item.lon != null ? (
            `${item.lat.toFixed(5)}, ${item.lon.toFixed(5)}`
          ) : (
            <Missing />
          )}
        </dd>
        <dt className="text-text-secondary">Device</dt>
        <dd>
          {item.deviceId ?? <Missing />}
          {same(item.deviceId, other.deviceId) && <Same />}
        </dd>
        <dt className="text-text-secondary">Collected by</dt>
        <dd>
          {item.collector ?? <Missing />}
          {same(item.collector, other.collector) && <Same />}
        </dd>
        <dt className="text-text-secondary">SHA-256</dt>
        <dd>
          <HashGlyph sha256={item.sha256} size="sm" compareWith={other.sha256} />
        </dd>
      </dl>
    </div>
  );
}

const Missing = () => <span className="text-text-tertiary">not recorded</span>;
const Same = () => <span className="ml-2 text-caption text-state-verified">same on both</span>;
