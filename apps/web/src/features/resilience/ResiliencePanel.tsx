import {
  getResilienceDashboardQueryKey,
  useApproveRecovery,
  useRejectRecovery,
  useRequestRecovery,
  useResilienceDashboard,
  useRunResilienceScan,
  type CopyState,
  type Recovery,
  type ResilienceScan,
  type StoredCopy,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { ScanSearch, ShieldCheck } from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { Button } from '@/components/ui/button';
import { Input, Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { cn } from '@/lib/cn';
import { formatInstant } from '@/lib/format';

// Availability is not integrity (spec §4): an outage, a missing object and a corrupt copy are different states with
// different responses, so each has its own wording.
const STATE: Record<CopyState, { label: string; hint: string; tone: string }> = {
  HEALTHY: { label: 'Healthy', hint: '', tone: 'border-state-verified text-state-verified' },
  UNAVAILABLE: {
    label: 'Unavailable',
    hint: 'The store did not answer. Nothing is known to be lost; it clears when the store is back.',
    tone: 'border-state-pending text-state-pending',
  },
  MISSING: {
    label: 'Missing',
    hint: 'The store answered but the object is not there.',
    tone: 'border-state-mismatch text-state-mismatch',
  },
  CORRUPT: {
    label: 'Hash mismatch',
    hint: 'The stored bytes no longer match the recorded hash. Escalated; the copy is kept as found.',
    tone: 'border-state-mismatch text-state-mismatch',
  },
};

const RECOVERY: Record<Recovery['status'], { label: string; tone: string }> = {
  PENDING: { label: 'Waiting for a second supervisor', tone: 'text-state-pending' },
  EXECUTED: { label: 'Restored and read back', tone: 'text-state-verified' },
  FAILED: { label: 'Failed, needs a person', tone: 'text-state-mismatch' },
  REJECTED: { label: 'Rejected', tone: 'text-text-secondary' },
};

function StateChip({ state }: { state: CopyState }) {
  return (
    <span
      className={cn('rounded-input border px-2 py-0.5 text-caption font-medium', STATE[state].tone)}
    >
      {STATE[state].label}
    </span>
  );
}

/**
 * Storage resilience (spec §17): the copy-state grid, the last scans, copies that need attention and recovery
 * requests. Recovery restores a copy from a verified one; it needs a supervisor other than the requester.
 */
export function ResiliencePanel({
  canOperate,
  canApprove,
  userId,
}: {
  canOperate: boolean;
  canApprove: boolean;
  userId: string | null;
}) {
  const qc = useQueryClient();
  const q = useResilienceDashboard({ query: { refetchInterval: 30_000 } });
  const scan = useRunResilienceScan();
  const [note, setNote] = useState<{ error: boolean; text: string } | null>(null);
  const refresh = () => qc.invalidateQueries({ queryKey: getResilienceDashboardQueryKey() });

  const runScan = async (kind: 'AVAILABILITY' | 'INTEGRITY') => {
    setNote(null);
    try {
      const r = await scan.mutateAsync({ data: { kind } });
      setNote({
        error: false,
        text: `${kind === 'AVAILABILITY' ? 'Availability' : 'Integrity'} scan: ${r.objects} copies, ${r.healthy} healthy, ${r.unavailable} unavailable, ${r.missing} missing, ${r.corrupt} hash mismatch.`,
      });
      await refresh();
    } catch (e) {
      setNote({ error: true, text: errorMessage(e) });
    }
  };

  if (q.isPending) return <Loading label="Loading storage health" />;
  if (q.isError)
    return <ProblemState error={q.error} what="storage health" onRetry={() => void q.refetch()} />;
  const d = q.data;

  return (
    <div className="flex flex-col gap-6">
      <section
        aria-label="Copy states"
        className="raised flex flex-col rounded-card border border-line-subtle"
      >
        <header className="flex flex-col gap-3 border-b border-line-subtle p-4 md:flex-row md:items-center md:justify-between">
          <div className="flex flex-col gap-1">
            <h2 className="text-title">Stored copies</h2>
            <p className="text-body-s text-text-secondary">
              Presence checked every {Math.round(d.intervals.availabilitySeconds / 60)} min, hashes
              every {Math.round(d.intervals.integritySeconds / 3600)} h.
            </p>
          </div>
          {canOperate && (
            <div className="flex flex-wrap gap-2">
              <Button
                variant="secondary"
                disabled={scan.isPending}
                onClick={() => void runScan('AVAILABILITY')}
              >
                <ScanSearch aria-hidden />
                Check presence
              </Button>
              <Button disabled={scan.isPending} onClick={() => void runScan('INTEGRITY')}>
                <ShieldCheck aria-hidden />
                {scan.isPending ? 'Scanning…' : 'Check hashes'}
              </Button>
            </div>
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
        <table className="w-full text-body-s">
          <thead className="text-left text-caption text-text-secondary">
            <tr>
              <th className="p-4 font-medium">Store</th>
              <th className="p-4 font-medium">Healthy</th>
              <th className="p-4 font-medium">Unavailable</th>
              <th className="p-4 font-medium">Missing</th>
              <th className="p-4 font-medium">Hash mismatch</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-line-subtle font-mono">
            {d.grid.map((g) => (
              <tr key={g.backend}>
                <th scope="row" className="p-4 text-left font-sans font-medium">
                  {g.backend === 'IPFS' ? 'IPFS (primary)' : 'S3 (replica)'}
                </th>
                <td className="p-4">{g.healthy}</td>
                <td className={cn('p-4', g.unavailable > 0 && 'text-state-pending')}>
                  {g.unavailable}
                </td>
                <td className={cn('p-4', g.missing > 0 && 'text-state-mismatch')}>{g.missing}</td>
                <td className={cn('p-4', g.corrupt > 0 && 'text-state-mismatch')}>{g.corrupt}</td>
              </tr>
            ))}
          </tbody>
        </table>
        <dl className="grid gap-x-6 gap-y-1 border-t border-line-subtle p-4 text-caption md:grid-cols-[auto_1fr]">
          <ScanLine label="Last presence check" s={d.lastAvailabilityScan} />
          <ScanLine label="Last hash check" s={d.lastIntegrityScan} />
        </dl>
      </section>

      <section
        aria-label="Copies needing attention"
        className="raised flex flex-col rounded-card border border-line-subtle"
      >
        <h2 className="border-b border-line-subtle p-4 text-title">Needs attention</h2>
        {d.problems.length === 0 ? (
          <EmptyState
            title="Every copy is healthy"
            body="As of the last scans. A new scan may find something these did not."
          />
        ) : (
          <ul className="divide-y divide-line-subtle">
            {d.problems.map((p) => (
              <ProblemRow key={p.id} p={p} canOperate={canOperate} onDone={refresh} />
            ))}
          </ul>
        )}
      </section>

      <section
        aria-label="Recoveries"
        className="raised flex flex-col rounded-card border border-line-subtle"
      >
        <h2 className="border-b border-line-subtle p-4 text-title">Recoveries</h2>
        {d.recoveries.length === 0 ? (
          <EmptyState title="No recovery yet" body="Requests and their outcomes appear here." />
        ) : (
          <ul className="divide-y divide-line-subtle">
            {d.recoveries.map((r) => (
              <RecoveryRow
                key={r.id}
                r={r}
                canDecide={canApprove && r.status === 'PENDING' && r.requestedBy?.id !== userId}
                isRequester={r.requestedBy?.id === userId}
                onDone={refresh}
              />
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}

function ScanLine({ label, s }: { label: string; s: ResilienceScan | null }) {
  return (
    <>
      <dt className="text-text-secondary">{label}</dt>
      <dd>
        {s
          ? `${formatInstant(s.finishedAt)} · ${s.trigger === 'SCHEDULED' ? 'scheduled' : 'manual'} · ${s.objects} copies, ${s.changed} changed`
          : 'not run yet'}
      </dd>
    </>
  );
}

function ProblemRow({
  p,
  canOperate,
  onDone,
}: {
  p: StoredCopy;
  canOperate: boolean;
  onDone: () => Promise<void>;
}) {
  const ask = useRequestRecovery();
  const [open, setOpen] = useState(false);
  const [reason, setReason] = useState('');
  const [error, setError] = useState<string | null>(null);
  const fieldId = `reason-${p.id}`;

  const submit = async () => {
    setError(null);
    try {
      await ask.mutateAsync({ data: { storageObjectId: p.id, reason: reason.trim() } });
      setOpen(false);
      await onDone();
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <li className="flex flex-col gap-2 p-4">
      <div className="flex flex-wrap items-center gap-3">
        <span className="font-mono text-body font-medium">{p.evidenceCode}</span>
        <span className="text-caption text-text-secondary">
          {p.backend === 'IPFS' ? 'IPFS (primary)' : 'S3 (replica)'}
        </span>
        <StateChip state={p.state} />
        <span className="text-caption text-text-secondary">
          since {p.stateSince ? formatInstant(p.stateSince) : 'unknown'}
        </span>
      </div>
      <p className="text-body-s text-text-secondary">{STATE[p.state].hint}</p>
      {p.pendingRecoveryId ? (
        <p className="text-caption text-state-pending">A recovery request is waiting.</p>
      ) : !p.recoverable ? (
        <p className="text-caption text-text-secondary">
          {p.state === 'UNAVAILABLE'
            ? 'Not offered for recovery: wait for the store, then check presence again.'
            : 'No healthy copy to recover from. Escalate; nothing will be overwritten.'}
        </p>
      ) : (
        canOperate &&
        (open ? (
          <div className="flex flex-col gap-2 md:max-w-xl">
            <Label htmlFor={fieldId}>Why restore this copy?</Label>
            <Input
              id={fieldId}
              value={reason}
              maxLength={500}
              onChange={(e) => setReason(e.target.value)}
            />
            <div className="flex gap-2">
              <Button
                size="sm"
                disabled={ask.isPending || reason.trim().length < 3}
                onClick={() => void submit()}
              >
                Request recovery
              </Button>
              <Button size="sm" variant="ghost" onClick={() => setOpen(false)}>
                Cancel
              </Button>
            </div>
          </div>
        ) : (
          <div>
            <Button size="sm" variant="secondary" onClick={() => setOpen(true)}>
              Request recovery
            </Button>
          </div>
        ))
      )}
      {error && (
        <p role="alert" className="text-caption text-state-mismatch">
          {error}
        </p>
      )}
    </li>
  );
}

function RecoveryRow({
  r,
  canDecide,
  isRequester,
  onDone,
}: {
  r: Recovery;
  canDecide: boolean;
  isRequester: boolean;
  onDone: () => Promise<void>;
}) {
  const approve = useApproveRecovery();
  const reject = useRejectRecovery();
  const [error, setError] = useState<string | null>(null);
  const busy = approve.isPending || reject.isPending;
  const st = RECOVERY[r.status];

  // No optimistic update: the row changes only after the server has decided (and, on approval, restored).
  const decide = async (yes: boolean) => {
    setError(null);
    try {
      if (yes) await approve.mutateAsync({ id: r.id, data: {} });
      else await reject.mutateAsync({ id: r.id, data: {} });
      await onDone();
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <li className="flex flex-col gap-2 p-4">
      <div className="flex flex-wrap items-center gap-3">
        <span className="font-mono text-body font-medium">{r.evidenceCode}</span>
        <span className="text-caption text-text-secondary">
          {r.backend === 'IPFS' ? 'IPFS (primary)' : 'S3 (replica)'}
        </span>
        <StateChip state={r.condition} />
        <span className={cn('text-caption font-medium', st.tone)}>{st.label}</span>
      </div>
      <p className="text-body-s">{r.reason}</p>
      <p className="text-caption text-text-secondary">
        Requested by {r.requestedBy?.name ?? 'unknown'} · {formatInstant(r.requestedAt)}
        {r.decidedBy && r.decidedAt
          ? ` · decided by ${r.decidedBy.name} · ${formatInstant(r.decidedAt)}`
          : ''}
      </p>
      {r.recoveredSha256 && (
        <div className="flex flex-wrap items-center gap-2 text-caption text-text-secondary">
          Restored copy hash (read back) <HashGlyph sha256={r.recoveredSha256} />
        </div>
      )}
      {r.failureCode && <p className="text-caption text-state-mismatch">Failed: {r.failureCode}</p>}
      {r.status === 'PENDING' && isRequester && (
        <p className="text-caption text-text-secondary">
          You requested this; another supervisor must decide it.
        </p>
      )}
      {canDecide && (
        <div className="flex gap-2">
          <Button size="sm" disabled={busy} onClick={() => void decide(true)}>
            {approve.isPending ? 'Restoring…' : 'Approve and restore'}
          </Button>
          <Button size="sm" variant="danger" disabled={busy} onClick={() => void decide(false)}>
            Reject
          </Button>
        </div>
      )}
      {error && (
        <p role="alert" className="text-caption text-state-mismatch">
          {error}
        </p>
      )}
    </li>
  );
}
