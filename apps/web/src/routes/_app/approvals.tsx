import {
  getListApprovalsQueryKey,
  useCancelApproval,
  useDecideApproval,
  useListApprovals,
  type Approval,
  type ApprovalKind,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { createFileRoute, Link } from '@tanstack/react-router';
import { Check, Clock, X } from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent } from '@/components/ui/dialog';
import { Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { ORG_NAME } from '@/features/custody/CustodyPanel';
import { formatInstant } from '@/lib/format';

export const Route = createFileRoute('/_app/approvals')({ component: Page });

export const KIND_LABEL: Record<ApprovalKind, string> = {
  TRANSFER: 'Cross-organisation transfer',
  LEGAL_HOLD_SET: 'Place legal hold',
  LEGAL_HOLD_RELEASE: 'Release legal hold',
  DISPOSITION: 'Disposition (two approvers)',
  SEALED_ACCESS: 'Open sealed item',
};

const STATUS_STYLE: Record<Approval['status'], string> = {
  PENDING: 'border-state-pending text-state-pending',
  APPROVED: 'border-state-verified text-state-verified',
  EXECUTED: 'border-line-strong text-text-secondary',
  REJECTED: 'border-state-mismatch text-state-mismatch',
  CANCELLED: 'border-line-strong text-text-secondary',
  EXPIRED: 'border-line-strong text-text-secondary',
};

function Page() {
  const [view, setView] = useState<'pending' | 'mine'>('pending');
  const list = useListApprovals({ view });
  return (
    <>
      <PageHeader eyebrow="Inbox" title="Approvals" />
      <p className="mb-4 max-w-prose text-body-s text-text-secondary">
        Cross-organisation transfers, legal holds, disposition and sealed access need a
        supervisor&apos;s approval. You can never approve your own request; disposition needs two
        different approvers. Every request and decision is recorded on the ledger.
      </p>
      <div role="tablist" aria-label="Approvals view" className="mb-4 flex gap-2">
        {(['pending', 'mine'] as const).map((v) => (
          <Button
            key={v}
            role="tab"
            aria-selected={view === v}
            size="sm"
            variant={view === v ? 'primary' : 'secondary'}
            onClick={() => setView(v)}
          >
            {v === 'pending' ? 'Waiting for me' : 'My requests'}
          </Button>
        ))}
      </div>
      <div className="raised rounded-card border border-line-subtle">
        {list.isPending ? (
          <div className="p-4">
            <Loading label="Loading approvals" rows={3} />
          </div>
        ) : list.isError ? (
          <ProblemState error={list.error} what="approvals" onRetry={() => void list.refetch()} />
        ) : list.data.items.length === 0 ? (
          <EmptyState
            title={view === 'pending' ? 'Nothing waiting for you' : 'No requests yet'}
            body={
              view === 'pending'
                ? 'Requests from your organisation that need a supervisor’s decision appear here.'
                : 'Ask for an approval from an evidence item’s custody panel.'
            }
          />
        ) : (
          <ul className="divide-y divide-line-subtle">
            {list.data.items.map((a) => (
              <ApprovalRow key={a.id} a={a} />
            ))}
          </ul>
        )}
      </div>
    </>
  );
}

function ApprovalRow({ a }: { a: Approval }) {
  return (
    <li className="flex flex-col gap-3 p-4 md:flex-row md:items-start md:justify-between">
      <div className="flex min-w-0 flex-col gap-1">
        <div className="flex flex-wrap items-center gap-2">
          <span className="font-semibold">{KIND_LABEL[a.kind]}</span>
          {a.toOrg && <span className="text-body-s">→ {ORG_NAME[a.toOrg]}</span>}
          <span
            className={`rounded-input border px-2 py-0.5 text-caption ${STATUS_STYLE[a.status]}`}
          >
            {a.status.toLowerCase()}
          </span>
          {a.required > 1 && (
            <span className="text-caption text-text-secondary">
              {a.approvedCount} of {a.required} approvals
            </span>
          )}
        </div>
        <Link
          to="/evidence/$evidenceId"
          params={{ evidenceId: a.evidence.id }}
          className="text-body-s underline-offset-2 hover:underline"
        >
          <span className="font-mono">{a.evidence.code}</span> · {a.evidence.title} · {a.caseCode}
        </Link>
        <p className="text-body-s">“{a.reason}”</p>
        <p className="flex items-center gap-1 text-caption text-text-secondary">
          <Clock aria-hidden className="size-3" />
          Requested by {a.requester?.name ?? 'unknown'} · {formatInstant(a.createdAt)} · expires{' '}
          {formatInstant(a.expiresAt)}
        </p>
        {a.decisions.map((d, i) => (
          <p key={i} className="text-caption text-text-secondary">
            {d.decision === 'APPROVE' ? 'Approved' : 'Rejected'} by {d.user?.name ?? 'unknown'} ·{' '}
            {formatInstant(d.at)}
            {d.note ? ` · “${d.note}”` : ''}
          </p>
        ))}
      </div>
      <div className="flex shrink-0 gap-2">
        {a.can.decide && <DecideButtons a={a} />}
        {a.can.cancel && <CancelButton a={a} />}
      </div>
    </li>
  );
}

function useRefresh() {
  const qc = useQueryClient();
  return () =>
    qc.invalidateQueries({ queryKey: getListApprovalsQueryKey().slice(0, 1) as unknown[] });
}

function DecideButtons({ a }: { a: Approval }) {
  const decide = useDecideApproval();
  const refresh = useRefresh();
  const [error, setError] = useState<string | null>(null);
  const [open, setOpen] = useState(false);
  const [note, setNote] = useState('');
  const run = async (decision: 'APPROVE' | 'REJECT') => {
    setError(null);
    try {
      await decide.mutateAsync({
        id: a.id,
        data: { decision, ...(note.trim() ? { note: note.trim() } : {}) },
      });
      setOpen(false);
      await refresh();
    } catch (e) {
      setError(errorMessage(e));
    }
  };
  return (
    <>
      <Button size="sm" disabled={decide.isPending} onClick={() => void run('APPROVE')}>
        <Check aria-hidden /> {decide.isPending ? 'Recording…' : 'Approve'}
      </Button>
      <Dialog open={open} onOpenChange={(o) => !decide.isPending && setOpen(o)}>
        <Button size="sm" variant="secondary" onClick={() => setOpen(true)}>
          <X aria-hidden /> Reject
        </Button>
        <DialogContent
          title="Reject this request"
          description="Your name and note are recorded on the ledger. The requester can ask again."
          footer={
            <>
              <Button variant="ghost" onClick={() => setOpen(false)}>
                Back
              </Button>
              <Button
                variant="danger"
                disabled={decide.isPending || note.trim().length < 3}
                onClick={() => void run('REJECT')}
              >
                Reject request
              </Button>
            </>
          }
        >
          <Label htmlFor="ap-note">Note (required)</Label>
          <textarea
            id="ap-note"
            rows={3}
            className="w-full rounded-input border border-line-strong bg-bg-sunken px-3 py-2 text-body"
            value={note}
            onChange={(e) => setNote(e.target.value)}
          />
        </DialogContent>
      </Dialog>
      {error && (
        <p role="alert" className="text-caption text-state-mismatch">
          {error}
        </p>
      )}
    </>
  );
}

function CancelButton({ a }: { a: Approval }) {
  const cancel = useCancelApproval();
  const refresh = useRefresh();
  const [error, setError] = useState<string | null>(null);
  return (
    <>
      <Button
        size="sm"
        variant="ghost"
        disabled={cancel.isPending}
        onClick={() =>
          void cancel
            .mutateAsync({ id: a.id })
            .then(refresh)
            .catch((e: unknown) => setError(errorMessage(e)))
        }
      >
        Withdraw
      </Button>
      {error && (
        <p role="alert" className="text-caption text-state-mismatch">
          {error}
        </p>
      )}
    </>
  );
}
