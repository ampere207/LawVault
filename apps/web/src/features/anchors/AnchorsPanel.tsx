import {
  getListAnchorsQueryKey,
  useListAnchors,
  useRunAnchor,
  type Anchor,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Anchor as AnchorIcon, CircleCheck, Clock, Download, ExternalLink } from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { cn } from '@/lib/cn';
import { formatInstant } from '@/lib/format';

const STATUS: Record<Anchor['status'], { label: string; tone: string; dot: string }> = {
  PENDING: { label: 'Not sent yet', tone: 'border-state-pending', dot: 'bg-state-pending' },
  SUBMITTED: {
    label: 'Waiting for confirmations',
    tone: 'border-state-pending',
    dot: 'bg-state-pending',
  },
  CONFIRMED: { label: 'Confirmed', tone: 'border-state-verified', dot: 'bg-state-verified' },
  RECORDING: {
    label: 'Recording on ledger',
    tone: 'border-state-pending',
    dot: 'bg-state-pending',
  },
  RECORDED: {
    label: 'Anchored and recorded',
    tone: 'border-state-verified',
    dot: 'bg-state-verified',
  },
  FAILED: {
    label: 'Failed, needs a person',
    tone: 'border-state-mismatch',
    dot: 'bg-state-mismatch',
  },
};

const NETWORK: Record<Anchor['network'], string> = {
  POLYGON_AMOY: 'Polygon Amoy (testnet)',
  OTS: 'OpenTimestamps (calendar receipt)',
  NOOP: 'Not published (development mode)',
};

/**
 * Public anchors (spec §9.8): Merkle roots of ledger-event batches published outside the consortium. A root shows
 * the events existed when it was anchored; it says nothing about whether evidence content is true.
 */
export function AnchorsPanel({ canRun }: { canRun: boolean }) {
  const qc = useQueryClient();
  const q = useListAnchors({ limit: 50 }, { query: { refetchInterval: 15_000 } });
  const run = useRunAnchor();
  const [note, setNote] = useState<{ error: boolean; text: string } | null>(null);

  const anchorNow = async () => {
    setNote(null);
    try {
      const r = await run.mutateAsync();
      setNote({
        error: false,
        text: r.anchor
          ? `Batch ${r.anchor.batchId} built with ${r.anchor.eventCount} event(s).`
          : 'Nothing new to anchor.',
      });
      await qc.invalidateQueries({ queryKey: getListAnchorsQueryKey() });
    } catch (e) {
      setNote({ error: true, text: errorMessage(e) });
    }
  };

  return (
    <section
      aria-label="Public anchors"
      className="raised flex flex-col rounded-card border border-line-subtle"
    >
      <header className="flex flex-col gap-3 border-b border-line-subtle p-4 md:flex-row md:items-center md:justify-between">
        <div className="flex max-w-2xl flex-col gap-1">
          <h2 className="text-title">Anchor batches</h2>
          {q.data && (
            <p className="text-body-s text-text-secondary">
              Mode <span className="font-mono">{q.data.mode}</span> ·{' '}
              {q.data.intervalSeconds > 0
                ? `every ${Math.round(q.data.intervalSeconds / 60)} min`
                : 'on demand only'}{' '}
              · {q.data.unanchoredEvents} ledger event(s) waiting for the next batch
            </p>
          )}
        </div>
        {canRun && (
          <Button disabled={run.isPending} onClick={() => void anchorNow()}>
            <AnchorIcon aria-hidden />
            {run.isPending ? 'Anchoring…' : 'Anchor now'}
          </Button>
        )}
      </header>
      {note && (
        <p
          role={note.error ? 'alert' : 'status'}
          className={cn(
            'border-b border-line-subtle p-4 text-body-s',
            note.error ? 'text-state-mismatch' : 'text-text-secondary',
          )}
        >
          {note.text}
        </p>
      )}
      {q.isPending ? (
        <Loading label="Loading anchors" />
      ) : q.isError ? (
        <ProblemState error={q.error} what="anchors" onRetry={() => void q.refetch()} />
      ) : q.data.items.length === 0 ? (
        <EmptyState
          title="No anchor batch yet"
          body="Ledger events are batched on the schedule above, or when a supervisor presses Anchor now."
        />
      ) : (
        <ul className="divide-y divide-line-subtle">
          {q.data.items.map((a) => (
            <AnchorRow key={a.id} a={a} />
          ))}
        </ul>
      )}
    </section>
  );
}

/**
 * OpenTimestamps state of a batch. The Bitcoin block height is read from the upgraded receipt; LawVault does not
 * check it against a Bitcoin block header (the public verify portal does, and so does `ots verify`).
 */
export function OtsState({ batchId, ots }: { batchId: number; ots: NonNullable<Anchor['ots']> }) {
  return (
    <div className="flex flex-wrap items-center gap-3">
      {ots.bitcoinHeight === null ? (
        <span className="inline-flex items-center gap-1.5">
          <Clock aria-hidden className="size-4 text-state-pending" />
          Calendar receipt only: not yet in a Bitcoin block
        </span>
      ) : (
        <span className="inline-flex items-center gap-1.5">
          <CircleCheck aria-hidden className="size-4 text-state-verified" />
          Bitcoin block {ots.bitcoinHeight}, read from the receipt
        </span>
      )}
      <span className="text-caption text-text-secondary">
        {ots.checkedAt
          ? `calendars last asked ${formatInstant(ots.checkedAt)}`
          : 'calendars not asked yet'}
      </span>
      <a
        href={`/api/v1/public/anchors/${batchId}/ots`}
        download={`lawvault-anchor-${batchId}.ots`}
        className="inline-flex items-center gap-1 text-brand-brass underline-offset-2 hover:underline"
      >
        <Download aria-hidden className="size-3.5" />
        Download .ots receipt
      </a>
    </div>
  );
}

const leafSummary = (k: NonNullable<Anchor['leafKinds']>) =>
  [
    k.custody && `${k.custody} custody event(s)`,
    k.dossier && `${k.dossier} dossier(s)`,
    k.auditBatch && `${k.auditBatch} audit-batch root(s)`,
  ]
    .filter(Boolean)
    .join(' · ') || 'no leaves';

function AnchorRow({ a }: { a: Anchor }) {
  const st = STATUS[a.status];
  return (
    <li className="flex flex-col gap-3 p-4">
      <div className="flex flex-wrap items-center gap-3">
        <span className="font-mono text-body font-medium">Batch {a.batchId}</span>
        <span
          className={cn(
            'inline-flex items-center gap-1.5 rounded-input border px-2 py-0.5 text-caption font-medium text-text-primary',
            st.tone,
          )}
        >
          <span aria-hidden className={cn('size-1.5 rounded-full', st.dot)} />
          {st.label}
        </span>
        <span className="text-caption text-text-secondary">
          {NETWORK[a.network]} · {a.eventCount} event(s) · {formatInstant(a.createdAt)}
        </span>
      </div>
      <dl className="grid gap-x-6 gap-y-2 text-body-s md:grid-cols-[auto_1fr]">
        <dt className="text-text-secondary">Merkle root</dt>
        <dd>
          <HashGlyph sha256={a.merkleRoot} />
        </dd>
        <dt className="text-text-secondary">Chain transaction</dt>
        <dd className="font-mono text-caption break-all">
          {a.explorerUrl ? (
            <a
              href={a.explorerUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-1 text-brand-brass underline-offset-2 hover:underline"
            >
              {a.txHash}
              <ExternalLink aria-hidden className="size-3.5" />
            </a>
          ) : (
            (a.txHash ?? '—')
          )}
        </dd>
        <dt className="text-text-secondary">Ledger record</dt>
        <dd className="font-mono text-caption break-all">{a.ledgerTxId ?? 'not yet'}</dd>
        {a.leafKinds && (
          <>
            <dt className="text-text-secondary">Leaves</dt>
            <dd>{leafSummary(a.leafKinds)}</dd>
          </>
        )}
        {a.ots && (
          <>
            <dt className="text-text-secondary">OpenTimestamps</dt>
            <dd>
              <OtsState batchId={a.batchId} ots={a.ots} />
            </dd>
          </>
        )}
      </dl>
      {a.lastError && (
        <p
          className={cn(
            'text-caption',
            a.status === 'FAILED' ? 'text-state-mismatch' : 'text-state-pending',
          )}
        >
          {a.status === 'FAILED' ? 'Failed: ' : `Retrying (attempt ${a.attempts}): `}
          {a.lastError}
        </p>
      )}
    </li>
  );
}
