import {
  getAuditBatchesQueryKey,
  useAuditBatches,
  useAuditRunBatches,
  useAuditVerifyBatch,
  type AuditBatch,
  type AuditBatchReport,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import {
  CircleAlert,
  CircleCheck,
  CircleHelp,
  Layers,
  ShieldCheck,
  type LucideIcon,
} from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { cn } from '@/lib/cn';
import { formatInstant } from '@/lib/format';

const STATUS: Record<AuditBatch['status'], { label: string; tone: string; dot: string }> = {
  RECORDING: {
    label: 'Recording on ledger',
    tone: 'border-state-pending',
    dot: 'bg-state-pending',
  },
  RECORDED: {
    label: 'Recorded on ledger',
    tone: 'border-state-verified',
    dot: 'bg-state-verified',
  },
  FAILED: {
    label: 'Failed, needs a person',
    tone: 'border-state-mismatch',
    dot: 'bg-state-mismatch',
  },
};

type Tone = 'ok' | 'bad' | 'unknown';
const TONE: Record<Tone, string> = {
  ok: 'text-state-verified',
  bad: 'text-state-mismatch',
  unknown: 'text-state-pending',
};
const MARK: Record<Tone, LucideIcon> = { ok: CircleCheck, bad: CircleAlert, unknown: CircleHelp };

function Mark({ tone }: { tone: Tone }) {
  const Icon = MARK[tone];
  return <Icon aria-hidden className={cn('mt-0.5 size-4 shrink-0', TONE[tone])} />;
}

/**
 * One verification, three separate results (spec §4 "availability ≠ integrity"): the hash chain, the recomputed
 * root, and the ledger record. A ledger that cannot be asked is "not checked", never a mismatch.
 */
export function BatchVerifyResult({ report }: { report: AuditBatchReport }) {
  const ledger: Record<AuditBatchReport['ledger']['state'], [Tone, string]> = {
    MATCHES: ['ok', 'The ledger holds the same root.'],
    DIFFERS: ['bad', 'The ledger holds a different root.'],
    NOT_RECORDED: ['bad', 'The ledger has no record of this batch.'],
    UNAVAILABLE: ['unknown', 'The ledger could not be asked, so this was not checked.'],
  };
  const rows: Array<[string, Tone, string]> = [
    [
      'Hash chain',
      report.chain.valid ? 'ok' : 'bad',
      report.chain.valid
        ? 'Every event links to the one before it.'
        : `Broken at event ${report.chain.firstBrokenSeq ?? '?'}: an event was changed after it was written.`,
    ],
    [
      'Merkle root',
      report.rootMatches ? 'ok' : 'bad',
      report.rootMatches
        ? `Recomputed from ${report.eventsFound} event(s); equals the frozen root.`
        : `Recomputed from ${report.eventsFound} of ${report.batch.eventCount} event(s); differs from the frozen root.`,
    ],
    ['Ledger record', ...ledger[report.ledger.state]],
  ];
  const overall: Tone = report.valid ? 'ok' : rows.some(([, t]) => t === 'bad') ? 'bad' : 'unknown';
  return (
    <div
      role="status"
      aria-label={`Batch ${report.batch.number} verification`}
      className="flex flex-col gap-2 rounded-input border border-line-subtle bg-bg-sunken p-3"
    >
      <p className="flex items-center gap-2 text-body-s font-medium text-text-primary">
        <Mark tone={overall} />
        {overall === 'ok'
          ? 'Verified: unchanged since it was batched.'
          : overall === 'bad'
            ? 'Mismatch: escalate, do not overwrite.'
            : 'Not fully checked: see below.'}
      </p>
      <dl className="grid gap-x-4 gap-y-1 text-body-s md:grid-cols-[10rem_1fr]">
        {rows.map(([label, tone, text]) => (
          <div key={label} className="contents">
            <dt className="text-text-secondary">{label}</dt>
            <dd className="flex gap-2">
              <Mark tone={tone} />
              <span>{text}</span>
            </dd>
          </div>
        ))}
      </dl>
    </div>
  );
}

function BatchRow({ b }: { b: AuditBatch }) {
  const [asked, setAsked] = useState(false);
  const v = useAuditVerifyBatch(b.id, { query: { enabled: asked, staleTime: 0, gcTime: 0 } });
  const st = STATUS[b.status];
  return (
    <li className="flex flex-col gap-3 p-4">
      <div className="flex flex-wrap items-center gap-3">
        <span className="font-mono text-body font-medium">Batch {b.number}</span>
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
          Events {b.fromSeq}–{b.toSeq} · {b.eventCount} event(s) · {formatInstant(b.createdAt)}
        </span>
        <Button
          variant="secondary"
          size="sm"
          className="ml-auto"
          disabled={v.isFetching}
          onClick={() => (asked ? void v.refetch() : setAsked(true))}
        >
          <ShieldCheck aria-hidden />
          {v.isFetching ? 'Verifying…' : 'Verify'}
        </Button>
      </div>
      <dl className="grid gap-x-6 gap-y-2 text-body-s md:grid-cols-[auto_1fr]">
        <dt className="text-text-secondary">Merkle root</dt>
        <dd>
          <HashGlyph sha256={b.merkleRoot} />
        </dd>
        <dt className="text-text-secondary">Ledger record</dt>
        <dd className="font-mono text-caption break-all">{b.ledgerTxId ?? 'not yet'}</dd>
      </dl>
      {b.lastError && (
        <p
          className={cn(
            'text-caption',
            b.status === 'FAILED' ? 'text-state-mismatch' : 'text-state-pending',
          )}
        >
          {b.lastError}
        </p>
      )}
      {v.isError && (
        <p role="alert" className="text-body-s text-state-mismatch">
          Could not verify: {errorMessage(v.error)}
        </p>
      )}
      {v.data && !v.isFetching && <BatchVerifyResult report={v.data} />}
    </li>
  );
}

/**
 * Audit-log batches (system admin): runs of the hash-chained audit log whose Merkle root is recorded on the ledger
 * and then anchored publicly. A batch shows the audit events have not changed since it was cut.
 */
export function AuditBatchesPanel() {
  const qc = useQueryClient();
  const q = useAuditBatches({ limit: 50 }, { query: { refetchInterval: 30_000 } });
  const run = useAuditRunBatches();
  const [note, setNote] = useState<{ error: boolean; text: string } | null>(null);

  const cut = async () => {
    setNote(null);
    try {
      const r = await run.mutateAsync();
      setNote({
        error: false,
        text:
          r.batches.length === 0
            ? 'No events waiting; nothing to batch.'
            : `Cut ${r.batches.length} batch(es): ${r.batches.map((b) => b.number).join(', ')}.`,
      });
      await qc.invalidateQueries({ queryKey: getAuditBatchesQueryKey() });
    } catch (e) {
      setNote({ error: true, text: errorMessage(e) });
    }
  };

  return (
    <section
      aria-label="Audit batches"
      className="raised flex flex-col rounded-card border border-line-subtle"
    >
      <header className="flex flex-col gap-3 border-b border-line-subtle p-4 md:flex-row md:items-center md:justify-between">
        <div className="flex flex-col gap-1">
          <h2 className="text-title">Audit batches</h2>
          {q.data && (
            <p className="text-body-s text-text-secondary">
              {q.data.unbatchedEvents} audit event(s) waiting for the next batch
            </p>
          )}
        </div>
        <Button disabled={run.isPending} onClick={() => void cut()}>
          <Layers aria-hidden />
          {run.isPending ? 'Cutting…' : 'Cut batch now'}
        </Button>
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
        <Loading label="Loading audit batches" />
      ) : q.isError ? (
        <ProblemState error={q.error} what="audit batches" onRetry={() => void q.refetch()} />
      ) : q.data.items.length === 0 ? (
        <EmptyState
          title="No audit batch yet"
          body="Audit events are batched on a schedule, or when you press Cut batch now."
        />
      ) : (
        <ul className="divide-y divide-line-subtle">
          {q.data.items.map((b) => (
            <BatchRow key={b.id} b={b} />
          ))}
        </ul>
      )}
    </section>
  );
}
