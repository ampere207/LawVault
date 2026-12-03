import {
  getGetCustodyInboxQueryKey,
  getGetCustodyQueryKey,
  getGetEvidenceQueryKey,
  useAcceptTransfer,
  useCancelTransfer,
  useGetCustody,
  useInitiateTransfer,
  useRejectTransfer,
  type CustodyEvent,
  type CustodyResult,
  type CustodyTimeline,
  type OrgCode,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { ArrowRightLeft, Clock, XCircle } from 'lucide-react';
import { useState } from 'react';
import { CustodyChain, type CustodyItem } from '@/components/ds/CustodyChain';
import { LedgerReceipt } from '@/components/ds/LedgerReceipt';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent } from '@/components/ui/dialog';
import { Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';

export const ORG_NAME: Record<OrgCode, string> = { POLICE: 'Police', FSL: 'FSL', COURT: 'Court' };

export const EVENT_LABEL: Record<string, string> = {
  REGISTERED: 'Registered',
  DERIVATIVE_REGISTERED: 'Derivative registered',
  TRANSFER_INITIATED: 'Transfer initiated',
  TRANSFER_ACCEPTED: 'Transfer accepted',
  TRANSFER_REJECTED: 'Transfer rejected',
  TRANSFER_CANCELLED: 'Transfer cancelled',
  EXAMINATION_STARTED: 'Examination started',
  EXAMINATION_COMPLETED: 'Examination completed',
  INTEGRITY_VERIFIED: 'Integrity verified',
  INTEGRITY_FAILED: 'Integrity check failed',
  SUBMITTED_TO_COURT: 'Submitted to court',
  COURT_ACKNOWLEDGED: 'Court acknowledged',
  LEGAL_HOLD_SET: 'Legal hold set',
  LEGAL_HOLD_RELEASED: 'Legal hold released',
  CORRECTION: 'Correction',
};

const FN_LABEL: Record<string, string> = {
  RegisterEvidence: 'Registration',
  InitiateTransfer: 'Transfer',
  AcceptTransfer: 'Acceptance',
  RejectTransfer: 'Rejection',
  CancelTransfer: 'Cancellation',
  RecordIntegrityCheck: 'Integrity record',
};

function summaryOf(e: CustodyEvent): string | undefined {
  const parts: string[] = [];
  if (e.fromOrg && e.toOrg && e.fromOrg !== e.toOrg)
    parts.push(`${ORG_NAME[e.fromOrg]} → ${ORG_NAME[e.toOrg]}`);
  if (e.toUser && e.type === 'TRANSFER_INITIATED') parts.push(`for ${e.toUser.name}`);
  if (e.reason) parts.push(`“${e.reason}”`);
  return parts.length ? parts.join(' · ') : undefined;
}

/** Ledger events → chain links; corrections annotate the link they correct (the original stays unchanged). */
export function toChain(events: CustodyEvent[]): CustodyItem[] {
  const corrections = new Map(
    events.filter((e) => e.type === 'CORRECTION' && e.refSeq).map((e) => [e.refSeq, e]),
  );
  return events
    .filter((e) => e.type !== 'CORRECTION')
    .map((e) => {
      const c = corrections.get(e.seq);
      const summary = summaryOf(e);
      return {
        kind: 'event' as const,
        id: String(e.seq),
        type: e.type,
        actor: { name: e.actor?.name ?? 'Unknown user', org: e.actorOrg },
        at: { value: e.occurredAt, source: 'LEDGER' as const },
        txId: e.ledgerTxId,
        ...(summary ? { summary } : {}),
        ...(c ? { correction: { txId: c.ledgerTxId, reason: c.reason ?? '' } } : {}),
      };
    });
}

function useApply(evidenceId: string) {
  const queryClient = useQueryClient();
  const [notice, setNotice] = useState<string | null>(null);
  const apply = async (r: CustodyResult) => {
    // Server state after the ledger answered — never a guess (no optimistic custody updates).
    queryClient.setQueryData(getGetCustodyQueryKey(evidenceId), r.timeline);
    setNotice(
      r.outcome === 'QUEUED'
        ? 'Saved, but the ledger could not be reached. It is retried automatically and is not in effect yet.'
        : null,
    );
    await Promise.all([
      queryClient.invalidateQueries({ queryKey: getGetEvidenceQueryKey(evidenceId) }),
      queryClient.invalidateQueries({ queryKey: getGetCustodyInboxQueryKey() }),
    ]);
  };
  return { apply, notice };
}

export function CustodyPanel({ evidenceId }: { evidenceId: string }) {
  const custody = useGetCustody(evidenceId);
  return (
    <section
      aria-labelledby="custody-h"
      className="raised flex flex-col gap-4 rounded-card border border-line-subtle p-4"
    >
      <h2 id="custody-h" className="text-heading font-semibold">
        Chain of custody
      </h2>
      {custody.isPending ? (
        <Loading label="Loading custody" rows={2} />
      ) : custody.isError ? (
        <ProblemState
          error={custody.error}
          what="the custody record"
          onRetry={() => void custody.refetch()}
        />
      ) : (
        <Timeline evidenceId={evidenceId} t={custody.data} />
      )}
    </section>
  );
}

function Timeline({ evidenceId, t }: { evidenceId: string; t: CustodyTimeline }) {
  const { apply, notice } = useApply(evidenceId);
  const last = t.events.at(-1);
  return (
    <div className="flex flex-col gap-4">
      {!t.onLedger && t.queued.length === 0 && (
        <p className="text-body-s text-text-secondary">
          This item is not on the ledger, so it has no custody record yet.
        </p>
      )}
      {t.queued.map((q) => (
        <p
          key={q.id}
          role={q.state === 'FAILED' ? 'alert' : 'status'}
          className={`flex items-start gap-2 rounded-input border px-3 py-2 text-body-s ${q.state === 'FAILED' ? 'border-state-mismatch' : 'border-state-pending'}`}
        >
          {q.state === 'FAILED' ? (
            <XCircle aria-hidden className="mt-0.5 size-4 shrink-0 text-state-mismatch" />
          ) : (
            <Clock aria-hidden className="mt-0.5 size-4 shrink-0 text-state-pending" />
          )}
          {q.state === 'FAILED'
            ? `The ledger refused: ${FN_LABEL[q.fn] ?? q.fn} — ${q.lastError ?? 'no reason given'}.`
            : `${FN_LABEL[q.fn] ?? q.fn} is waiting for the ledger${q.attempts ? ` (attempt ${q.attempts})` : ''}. Not in effect yet.`}
        </p>
      ))}
      {notice && (
        <p
          role="status"
          className="rounded-input border border-state-pending px-3 py-2 text-body-s"
        >
          {notice}
        </p>
      )}
      <PendingStep evidenceId={evidenceId} t={t} onDone={apply} />
      {t.can.initiateTransfer && (
        <TransferDialog evidenceId={evidenceId} holder={t.holderOrg} onDone={apply} />
      )}
      {t.events.length > 0 && <CustodyChain items={toChain(t.events)} />}
      {last && (
        <LedgerReceipt
          txId={last.ledgerTxId}
          blockNumber={last.blockNumber}
          org={last.actorOrg}
          label={EVENT_LABEL[last.type] ?? last.type}
        />
      )}
    </div>
  );
}

function PendingStep({
  evidenceId,
  t,
  onDone,
}: {
  evidenceId: string;
  t: CustodyTimeline;
  onDone: (r: CustodyResult) => Promise<void>;
}) {
  const accept = useAcceptTransfer();
  const [error, setError] = useState<string | null>(null);
  if (!t.pending) return null;
  const p = t.pending;
  const run = async () => {
    setError(null);
    try {
      await onDone(await accept.mutateAsync({ id: evidenceId, seq: p.seq, data: {} }));
    } catch (e) {
      setError(errorMessage(e));
    }
  };
  return (
    <div className="flex flex-col gap-3 rounded-input border border-state-pending p-3">
      <p className="flex items-center gap-2 text-body-s">
        <ArrowRightLeft aria-hidden className="size-4 text-state-pending" />
        {p.kind === 'COURT' ? 'Submitted to court' : 'Transfer'} to {ORG_NAME[p.toOrg]}
        {p.toUser ? ` (${p.toUser.name})` : ''} — waiting for the recipient to accept.
      </p>
      {error && (
        <p role="alert" className="text-body-s text-state-mismatch">
          {error}
        </p>
      )}
      {(t.can.accept || t.can.reject || t.can.cancel) && (
        <div className="flex flex-wrap gap-2">
          {t.can.accept && (
            <Button size="sm" disabled={accept.isPending} onClick={() => void run()}>
              {accept.isPending ? 'Recording on ledger…' : 'Accept custody'}
            </Button>
          )}
          {t.can.reject && (
            <ReasonDialog kind="reject" evidenceId={evidenceId} seq={p.seq} onDone={onDone} />
          )}
          {t.can.cancel && (
            <ReasonDialog kind="cancel" evidenceId={evidenceId} seq={p.seq} onDone={onDone} />
          )}
        </div>
      )}
    </div>
  );
}

const field =
  'rounded-input border border-line-strong bg-bg-sunken px-3 py-2 text-body text-text-primary focus-visible:border-brand-brass focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none';

function ReasonDialog({
  kind,
  evidenceId,
  seq,
  onDone,
}: {
  kind: 'reject' | 'cancel';
  evidenceId: string;
  seq: number;
  onDone: (r: CustodyResult) => Promise<void>;
}) {
  const reject = useRejectTransfer();
  const cancel = useCancelTransfer();
  const busy = reject.isPending || cancel.isPending;
  const [open, setOpen] = useState(false);
  const [reason, setReason] = useState('');
  const [error, setError] = useState<string | null>(null);
  const required = kind === 'reject';
  const submit = async () => {
    const r = reason.trim();
    if (required ? r.length < 3 : r.length > 0 && r.length < 3) {
      setError('Give a reason of at least 3 characters.');
      return;
    }
    setError(null);
    try {
      const args = { id: evidenceId, seq, data: r ? { reason: r } : {} };
      const res =
        kind === 'reject'
          ? await reject.mutateAsync({ ...args, data: { reason: r } })
          : await cancel.mutateAsync(args);
      setOpen(false);
      await onDone(res);
    } catch (e) {
      setError(errorMessage(e));
    }
  };
  return (
    <Dialog
      open={open}
      onOpenChange={(o) => {
        if (busy) return;
        setReason('');
        setError(null);
        setOpen(o);
      }}
    >
      <Button size="sm" variant="secondary" onClick={() => setOpen(true)}>
        {kind === 'reject' ? 'Reject' : 'Cancel transfer'}
      </Button>
      <DialogContent
        title={kind === 'reject' ? 'Reject this transfer' : 'Cancel this transfer'}
        description="Recorded on the ledger with your name and reason. The item stays with its current holder."
        footer={
          <>
            <Button variant="ghost" disabled={busy} onClick={() => setOpen(false)}>
              Back
            </Button>
            <Button variant="danger" disabled={busy} onClick={() => void submit()}>
              {busy
                ? 'Recording on ledger…'
                : kind === 'reject'
                  ? 'Reject transfer'
                  : 'Cancel transfer'}
            </Button>
          </>
        }
      >
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="custody-reason">Reason{required ? '' : ' (optional)'}</Label>
          <textarea
            id="custody-reason"
            rows={3}
            className={field}
            value={reason}
            onChange={(e) => setReason(e.target.value)}
          />
          {error && (
            <span role="alert" className="text-caption text-state-mismatch">
              {error}
            </span>
          )}
        </div>
      </DialogContent>
    </Dialog>
  );
}

function TransferDialog({
  evidenceId,
  holder,
  onDone,
}: {
  evidenceId: string;
  holder: OrgCode | null;
  onDone: (r: CustodyResult) => Promise<void>;
}) {
  const initiate = useInitiateTransfer();
  const choices = (['POLICE', 'FSL', 'COURT'] as const).filter((o) => o !== holder);
  const [open, setOpen] = useState(false);
  const [toOrg, setToOrg] = useState<OrgCode>(choices[0] ?? 'FSL');
  const [reason, setReason] = useState('');
  const [error, setError] = useState<string | null>(null);
  const submit = async () => {
    if (reason.trim().length < 3) {
      setError('Give a reason of at least 3 characters.');
      return;
    }
    setError(null);
    try {
      const r = await initiate.mutateAsync({
        id: evidenceId,
        data: { toOrg, reason: reason.trim() },
      });
      setOpen(false);
      await onDone(r);
    } catch (e) {
      setError(errorMessage(e));
    }
  };
  return (
    <Dialog
      open={open}
      onOpenChange={(o) => {
        if (initiate.isPending) return;
        setReason('');
        setError(null);
        setOpen(o);
      }}
    >
      <Button variant="secondary" className="self-start" onClick={() => setOpen(true)}>
        <ArrowRightLeft aria-hidden /> Transfer custody
      </Button>
      <DialogContent
        title="Transfer custody"
        description="The receiving organisation must accept before custody changes. Every step is recorded on the ledger."
        footer={
          <>
            <Button variant="ghost" disabled={initiate.isPending} onClick={() => setOpen(false)}>
              Cancel
            </Button>
            <Button disabled={initiate.isPending} onClick={() => void submit()}>
              {initiate.isPending ? 'Recording on ledger…' : 'Send transfer'}
            </Button>
          </>
        }
      >
        <div className="flex flex-col gap-4">
          {error && (
            <p
              role="alert"
              className="rounded-input border border-state-mismatch px-3 py-2 text-body-s"
            >
              {error}
            </p>
          )}
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="tr-org">To</Label>
            <select
              id="tr-org"
              className={`h-11 ${field}`}
              value={toOrg}
              onChange={(e) => setToOrg(e.target.value as OrgCode)}
            >
              {choices.map((o) => (
                <option key={o} value={o}>
                  {ORG_NAME[o]}
                </option>
              ))}
            </select>
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="tr-reason">Reason</Label>
            <textarea
              id="tr-reason"
              rows={3}
              className={field}
              placeholder="e.g. Send for image examination"
              value={reason}
              onChange={(e) => setReason(e.target.value)}
            />
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
}
