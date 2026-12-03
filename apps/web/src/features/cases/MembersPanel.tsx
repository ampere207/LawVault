import {
  getGetCaseQueryKey,
  getListCaseMemberCandidatesQueryKey,
  getListCaseMembersQueryKey,
  useAddCaseMember,
  useListCaseMemberCandidates,
  useListCaseMembers,
  useRemoveCaseMember,
  type CaseDetail,
  type CaseMember,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { UserPlus } from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { OrgChip } from '@/components/ds/OrgChip';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogTrigger } from '@/components/ui/dialog';
import { Label } from '@/components/ui/input';
import { ROLE_LABEL } from '@/features/admin/labels';
import { errorMessage } from '@/features/auth/errors';
import { formatInstant } from '@/lib/format';
import { CASE_ROLE } from './labels';

export function MembersPanel({ c }: { c: CaseDetail }) {
  const members = useListCaseMembers(c.id);
  if (members.isPending)
    return (
      <div aria-busy="true" aria-label="Loading members" className="flex flex-col gap-3 p-4">
        {[0, 1, 2].map((i) => (
          <div key={i} className="h-10 animate-pulse rounded-input bg-bg-overlay" />
        ))}
      </div>
    );
  if (members.isError)
    return (
      <EmptyState
        title={members.error instanceof TypeError ? 'You’re offline' : 'Couldn’t load members'}
        body={errorMessage(members.error)}
        action={
          <Button variant="secondary" onClick={() => void members.refetch()}>
            Try again
          </Button>
        }
      />
    );
  return (
    <div className="flex flex-col gap-4 p-4">
      {c.can.manageMembers && (
        <div className="flex justify-end">
          <AddMemberDialog caseId={c.id} />
        </div>
      )}
      <ul aria-label="Case members" className="flex flex-col divide-y divide-line-subtle">
        {members.data.items.map((m) => (
          <MemberRow key={m.user.id} caseId={c.id} m={m} canManage={c.can.manageMembers} />
        ))}
      </ul>
    </div>
  );
}

function MemberRow({
  caseId,
  m,
  canManage,
}: {
  caseId: string;
  m: CaseMember;
  canManage: boolean;
}) {
  const queryClient = useQueryClient();
  const remove = useRemoveCaseMember();
  const [confirm, setConfirm] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const doRemove = async () => {
    setError(null);
    try {
      await remove.mutateAsync({ id: caseId, userId: m.user.id });
      setConfirm(false);
      await queryClient.invalidateQueries({ queryKey: getListCaseMembersQueryKey(caseId) });
    } catch (e) {
      setError(errorMessage(e));
    }
  };
  return (
    <li className="flex flex-wrap items-center gap-3 py-3">
      <div className="flex min-w-0 flex-1 flex-col">
        <span className="font-medium text-text-primary">{m.user.name}</span>
        <span className="text-caption text-text-secondary">
          {m.roles.map((r) => ROLE_LABEL[r]).join(', ')} · added {formatInstant(m.addedAt)}
        </span>
      </div>
      <OrgChip org={m.user.org} />
      <span className="w-20 text-body-s text-text-secondary">{CASE_ROLE[m.caseRole]}</span>
      {canManage && m.caseRole !== 'LEAD' && (
        <Dialog open={confirm} onOpenChange={(o) => !remove.isPending && setConfirm(o)}>
          <DialogTrigger asChild>
            <Button variant="ghost" size="sm">
              Remove
            </Button>
          </DialogTrigger>
          <DialogContent
            title={`Remove ${m.user.name}?`}
            description="They lose access to this case immediately. Their past actions stay in the audit log."
            footer={
              <>
                <Button
                  variant="ghost"
                  onClick={() => setConfirm(false)}
                  disabled={remove.isPending}
                >
                  Cancel
                </Button>
                <Button
                  variant="danger"
                  onClick={() => void doRemove()}
                  disabled={remove.isPending}
                >
                  {remove.isPending ? 'Removing…' : 'Remove'}
                </Button>
              </>
            }
          >
            {error && (
              <p role="alert" className="text-body-s text-state-mismatch">
                {error}
              </p>
            )}
          </DialogContent>
        </Dialog>
      )}
    </li>
  );
}

function AddMemberDialog({ caseId }: { caseId: string }) {
  const queryClient = useQueryClient();
  const [open, setOpen] = useState(false);
  const [userId, setUserId] = useState('');
  const [caseRole, setCaseRole] = useState<'MEMBER' | 'ANALYST' | 'REVIEWER'>('MEMBER');
  const [idempotencyKey, setIdempotencyKey] = useState(() => crypto.randomUUID());
  const [error, setError] = useState<string | null>(null);
  const candidates = useListCaseMemberCandidates(caseId, { query: { enabled: open } });
  const add = useAddCaseMember({ request: { headers: { 'Idempotency-Key': idempotencyKey } } });

  const onOpenChange = (next: boolean) => {
    if (add.isPending) return;
    if (next) {
      setUserId('');
      setCaseRole('MEMBER');
      setError(null);
      setIdempotencyKey(crypto.randomUUID());
    }
    setOpen(next);
  };

  const submit = async () => {
    if (!userId) return setError('Choose a person to add.');
    setError(null);
    try {
      await add.mutateAsync({ id: caseId, data: { userId, caseRole } });
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: getListCaseMembersQueryKey(caseId) }),
        queryClient.invalidateQueries({ queryKey: getListCaseMemberCandidatesQueryKey(caseId) }),
        queryClient.invalidateQueries({ queryKey: getGetCaseQueryKey(caseId) }),
      ]);
      setOpen(false);
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  const select =
    'h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body text-text-primary focus-visible:border-brand-brass focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none';

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button variant="secondary">
          <UserPlus aria-hidden /> Add member
        </Button>
      </DialogTrigger>
      <DialogContent
        title="Add a case member"
        description="Members see this case and its evidence according to their role."
        footer={
          <>
            <Button variant="ghost" onClick={() => onOpenChange(false)} disabled={add.isPending}>
              Cancel
            </Button>
            <Button onClick={() => void submit()} disabled={add.isPending || !candidates.isSuccess}>
              {add.isPending ? 'Adding…' : 'Add member'}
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
            <Label htmlFor="am-user">Person</Label>
            {candidates.isError ? (
              <p className="text-body-s text-text-secondary">{errorMessage(candidates.error)}</p>
            ) : (
              <select
                id="am-user"
                className={select}
                value={userId}
                disabled={!candidates.isSuccess}
                onChange={(e) => setUserId(e.target.value)}
              >
                <option value="">{candidates.isSuccess ? 'Choose…' : 'Loading…'}</option>
                {candidates.data?.items.map((u) => (
                  <option key={u.id} value={u.id}>
                    {u.name} — {u.roles.map((r) => ROLE_LABEL[r]).join(', ')} ({u.org})
                  </option>
                ))}
              </select>
            )}
          </div>
          <div className="flex flex-col gap-1.5">
            <Label htmlFor="am-role">Role in this case</Label>
            <select
              id="am-role"
              className={select}
              value={caseRole}
              onChange={(e) => setCaseRole(e.target.value as typeof caseRole)}
            >
              <option value="MEMBER">{CASE_ROLE.MEMBER}</option>
              <option value="ANALYST">{CASE_ROLE.ANALYST}</option>
              <option value="REVIEWER">{CASE_ROLE.REVIEWER}</option>
            </select>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
}
