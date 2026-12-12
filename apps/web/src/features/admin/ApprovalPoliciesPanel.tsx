import {
  getListApprovalPoliciesQueryKey,
  useListApprovalPolicies,
  useUpdateApprovalPolicy,
  type ApprovalKind,
  type ApprovalPolicy,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Pencil } from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogTrigger } from '@/components/ui/dialog';
import { Input, Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { formatInstant } from '@/lib/format';

export const KIND_LABEL: Record<ApprovalKind, string> = {
  TRANSFER: 'Transfer to another organisation',
  LEGAL_HOLD_SET: 'Place a legal hold',
  LEGAL_HOLD_RELEASE: 'Release a legal hold',
  DISPOSITION: 'Disposition (return or destroy)',
  SEALED_ACCESS: 'Open a sealed item',
};

const hours = (h: number) => (h % 24 === 0 ? `${h / 24} day${h === 24 ? '' : 's'}` : `${h} h`);

/** The policy table. Presentational: stories and tests render it with plain data. */
export function ApprovalPoliciesTable({
  items,
  canEdit,
  maxApprovers,
  maxTtlHours,
}: {
  items: ApprovalPolicy[];
  canEdit: boolean;
  maxApprovers: number;
  maxTtlHours: number;
}) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-left text-body-s">
        <caption className="sr-only">Approval policies</caption>
        <thead>
          <tr className="border-b border-line-subtle">
            {[
              'Action',
              'Approvers needed',
              'Request open for',
              'Chaincode minimum',
              'Last changed',
              '',
            ].map((h) => (
              <th
                key={h || 'actions'}
                scope="col"
                className="px-4 py-3 text-caption font-medium tracking-wider text-text-secondary uppercase"
              >
                {h || <span className="sr-only">Actions</span>}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {items.map((p) => (
            <tr key={p.kind} className="border-b border-line-subtle last:border-0">
              <th scope="row" className="px-4 py-3 font-medium text-text-primary">
                {KIND_LABEL[p.kind]}
                <span className="block font-mono text-caption font-normal text-text-secondary">
                  {p.kind}
                </span>
              </th>
              <td className="px-4 py-3 tabular">{p.requiredApprovers}</td>
              <td className="px-4 py-3 tabular">{hours(p.ttlHours)}</td>
              <td className="px-4 py-3 tabular text-text-secondary">{p.minimumApprovers}</td>
              <td className="px-4 py-3 text-text-secondary">
                {p.updatedBy ? (
                  <>
                    {p.updatedBy.name}
                    <span className="block tabular text-caption">{formatInstant(p.updatedAt)}</span>
                  </>
                ) : (
                  'Default'
                )}
              </td>
              <td className="px-4 py-3 text-right">
                {canEdit && (
                  <EditPolicyDialog
                    policy={p}
                    maxApprovers={maxApprovers}
                    maxTtlHours={maxTtlHours}
                  />
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

/** Change one policy. Needs a reason (recorded in the audit log); the table updates only after the server agrees. */
function EditPolicyDialog({
  policy,
  maxApprovers,
  maxTtlHours,
}: {
  policy: ApprovalPolicy;
  maxApprovers: number;
  maxTtlHours: number;
}) {
  const qc = useQueryClient();
  const update = useUpdateApprovalPolicy();
  const [open, setOpen] = useState(false);
  const [approvers, setApprovers] = useState(String(policy.requiredApprovers));
  const [ttl, setTtl] = useState(String(policy.ttlHours));
  const [reason, setReason] = useState('');
  const [error, setError] = useState<string | null>(null);

  const a = Number(approvers);
  const t = Number(ttl);
  const approversOk = Number.isInteger(a) && a >= policy.minimumApprovers && a <= maxApprovers;
  const ttlOk = Number.isInteger(t) && t >= 1 && t <= maxTtlHours;
  const changed = a !== policy.requiredApprovers || t !== policy.ttlHours;
  const ok = approversOk && ttlOk && changed && reason.trim().length >= 5;

  const save = async () => {
    setError(null);
    try {
      await update.mutateAsync({
        kind: policy.kind,
        data: { requiredApprovers: a, ttlHours: t, reason: reason.trim() },
      });
      await qc.invalidateQueries({ queryKey: getListApprovalPoliciesQueryKey() });
      setOpen(false);
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  const id = `policy-${policy.kind}`;
  return (
    <Dialog
      open={open}
      onOpenChange={(o) => {
        if (update.isPending) return;
        if (o) {
          setApprovers(String(policy.requiredApprovers));
          setTtl(String(policy.ttlHours));
          setReason('');
          setError(null);
        }
        setOpen(o);
      }}
    >
      <DialogTrigger asChild>
        <Button variant="ghost" size="sm" aria-label={`Change policy: ${KIND_LABEL[policy.kind]}`}>
          <Pencil aria-hidden /> Change
        </Button>
      </DialogTrigger>
      <DialogContent
        title={`Change: ${KIND_LABEL[policy.kind]}`}
        description={`Applies to new requests only; open requests keep the rule they were created with. The chaincode refuses fewer than ${policy.minimumApprovers} approver(s) whatever is set here.`}
        footer={
          <>
            <Button variant="ghost" onClick={() => setOpen(false)} disabled={update.isPending}>
              Cancel
            </Button>
            <Button onClick={() => void save()} disabled={!ok || update.isPending}>
              {update.isPending ? 'Saving…' : 'Save policy'}
            </Button>
          </>
        }
      >
        <div className="grid gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-2">
            <Label htmlFor={`${id}-approvers`}>
              Approvers needed ({policy.minimumApprovers}–{maxApprovers})
            </Label>
            <Input
              id={`${id}-approvers`}
              type="number"
              inputMode="numeric"
              min={policy.minimumApprovers}
              max={maxApprovers}
              value={approvers}
              aria-invalid={!approversOk}
              onChange={(e) => setApprovers(e.target.value)}
            />
          </div>
          <div className="flex flex-col gap-2">
            <Label htmlFor={`${id}-ttl`}>Request open for, hours (1–{maxTtlHours})</Label>
            <Input
              id={`${id}-ttl`}
              type="number"
              inputMode="numeric"
              min={1}
              max={maxTtlHours}
              value={ttl}
              aria-invalid={!ttlOk}
              onChange={(e) => setTtl(e.target.value)}
            />
          </div>
          <div className="flex flex-col gap-2 sm:col-span-2">
            <Label htmlFor={`${id}-reason`}>Reason (recorded in the audit log)</Label>
            <Input
              id={`${id}-reason`}
              value={reason}
              maxLength={500}
              onChange={(e) => setReason(e.target.value)}
              placeholder="e.g. Two supervisors for external transfers, per SOP"
            />
          </div>
        </div>
        {error && (
          <p
            role="alert"
            className="mt-4 rounded-input border border-state-mismatch px-3 py-2 text-body-s"
          >
            {error}
          </p>
        )}
      </DialogContent>
    </Dialog>
  );
}

/** Approval policies: system admins change them; supervisors see them read-only. */
export function ApprovalPoliciesPanel({ canEdit }: { canEdit: boolean }) {
  const q = useListApprovalPolicies();
  return (
    <section
      aria-label="Approval policies"
      className="raised rounded-card border border-line-subtle"
    >
      {q.isPending ? (
        <Loading label="Loading approval policies" />
      ) : q.isError ? (
        <ProblemState error={q.error} what="approval policies" onRetry={() => void q.refetch()} />
      ) : q.data.items.length === 0 ? (
        <EmptyState title="No policies" body="Policies are created by the database migration." />
      ) : (
        <ApprovalPoliciesTable
          items={q.data.items}
          canEdit={canEdit}
          maxApprovers={q.data.maxApprovers}
          maxTtlHours={q.data.maxTtlHours}
        />
      )}
    </section>
  );
}
