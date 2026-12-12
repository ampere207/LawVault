import {
  getListDevicesQueryKey,
  useIssueDeviceEnrollCode,
  useListDevices,
  useListEnrollableUsers,
  useRevokeDevice,
  type Device,
  type EnrollCode,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { KeyRound, ShieldOff } from 'lucide-react';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogTrigger } from '@/components/ui/dialog';
import { Input, Label } from '@/components/ui/input';
import { errorMessage } from '@/features/auth/errors';
import { formatInstant } from '@/lib/format';
import { cn } from '@/lib/cn';

export const LEVEL_LABEL: Record<Device['securityLevel'], string> = {
  STRONGBOX: 'StrongBox',
  TEE: 'Trusted environment',
  SECURE_ENCLAVE: 'Secure Enclave',
  SOFTWARE: 'Software (dev only)',
};

/** How the key's attestation chain was judged. Only ROOT_VERIFIED ends in a pinned Google root. */
export const ATTESTATION: Record<
  NonNullable<Device['attestationState']> | 'UNCHECKED',
  { label: string; dot: string }
> = {
  ROOT_VERIFIED: { label: 'Google root verified', dot: 'bg-state-verified' },
  UNKNOWN_ROOT: { label: 'Root not recognised', dot: 'bg-state-mismatch' },
  NO_CHAIN: { label: 'No attestation', dot: 'bg-state-pending' },
  UNCHECKED: { label: 'Not checked yet', dot: 'bg-state-pending' },
};

const STATUS: Record<Device['status'], { label: string; dot: string }> = {
  ACTIVE: { label: 'Active', dot: 'bg-state-verified' },
  PENDING_LEDGER: { label: 'Waiting for ledger', dot: 'bg-state-pending' },
  REVOKED: { label: 'Revoked', dot: 'bg-state-mismatch' },
};

const select =
  'h-11 w-full rounded-input border border-line-strong bg-bg-sunken px-3 text-body text-text-primary focus-visible:border-brand-brass focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none';

/** Supervisor: issue a one-time enrolment code. The code is shown once and never stored in clear. */
export function EnrollCodeDialog() {
  const [open, setOpen] = useState(false);
  const [userId, setUserId] = useState('');
  const [issued, setIssued] = useState<EnrollCode | null>(null);
  const [error, setError] = useState<string | null>(null);
  const users = useListEnrollableUsers({ query: { enabled: open } });
  const issue = useIssueDeviceEnrollCode();

  const onOpenChange = (next: boolean) => {
    if (issue.isPending) return;
    if (next) {
      setIssued(null);
      setError(null);
      setUserId('');
    }
    setOpen(next);
  };

  const submit = async () => {
    setError(null);
    try {
      setIssued(await issue.mutateAsync({ data: { userId } }));
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  const name = users.data?.items.find((u) => u.id === userId)?.name ?? 'the officer';
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogTrigger asChild>
        <Button>
          <KeyRound aria-hidden /> Issue enrolment code
        </Button>
      </DialogTrigger>
      <DialogContent
        title={issued ? 'Enrolment code' : 'Issue an enrolment code'}
        description={
          issued
            ? `Give this code to ${name}. It works once and expires at ${formatInstant(issued.expiresAt)}. It will not be shown again.`
            : 'The officer enters it on their phone (Me → Enrol this phone). The phone then creates a signing key in its secure hardware.'
        }
        footer={
          issued ? (
            <Button onClick={() => setOpen(false)}>Done</Button>
          ) : (
            <>
              <Button variant="ghost" onClick={() => setOpen(false)} disabled={issue.isPending}>
                Cancel
              </Button>
              <Button onClick={() => void submit()} disabled={!userId || issue.isPending}>
                {issue.isPending ? 'Issuing…' : 'Issue code'}
              </Button>
            </>
          )
        }
      >
        {issued ? (
          <p
            aria-label="Enrolment code"
            className="rounded-card border border-line-strong bg-bg-sunken py-4 text-center font-mono text-h2 tracking-[0.2em] text-text-primary"
          >
            {issued.code}
          </p>
        ) : (
          <div className="flex flex-col gap-2">
            <Label htmlFor="enrol-user">Officer</Label>
            <select
              id="enrol-user"
              className={select}
              value={userId}
              onChange={(e) => setUserId(e.target.value)}
              disabled={users.isPending}
            >
              <option value="">
                {users.isPending ? 'Loading officers…' : 'Choose an officer'}
              </option>
              {users.data?.items.map((u) => (
                <option key={u.id} value={u.id}>
                  {u.name} ({u.username})
                </option>
              ))}
            </select>
            {users.isError && (
              <p role="alert" className="text-body-s text-state-mismatch">
                {errorMessage(users.error)}
              </p>
            )}
          </div>
        )}
        {error && (
          <p
            role="alert"
            className="rounded-input border border-state-mismatch px-3 py-2 text-body-s"
          >
            {error}
          </p>
        )}
      </DialogContent>
    </Dialog>
  );
}

/** Revoke with a reason. Captures from the phone are refused as soon as the server confirms. */
function RevokeButton({ device }: { device: Device }) {
  const queryClient = useQueryClient();
  const [open, setOpen] = useState(false);
  const [reason, setReason] = useState('');
  const [error, setError] = useState<string | null>(null);
  const revoke = useRevokeDevice();

  const run = async () => {
    setError(null);
    try {
      await revoke.mutateAsync({ id: device.id, params: { reason } });
      await queryClient.invalidateQueries({ queryKey: getListDevicesQueryKey() });
      setOpen(false);
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <Dialog
      open={open}
      onOpenChange={(o) => {
        if (revoke.isPending) return;
        if (o) {
          setReason('');
          setError(null);
        }
        setOpen(o);
      }}
    >
      <DialogTrigger asChild>
        <Button
          variant="ghost"
          size="sm"
          aria-label={`Revoke ${device.model} of ${device.userName}`}
        >
          <ShieldOff aria-hidden /> Revoke
        </Button>
      </DialogTrigger>
      <DialogContent
        title={`Revoke ${device.userName}’s phone?`}
        description="New captures from this phone are refused at once and the ledger device registry is updated. Evidence already registered keeps its record."
        footer={
          <>
            <Button variant="ghost" onClick={() => setOpen(false)} disabled={revoke.isPending}>
              Cancel
            </Button>
            <Button
              variant="danger"
              onClick={() => void run()}
              disabled={reason.trim().length < 3 || revoke.isPending}
            >
              {revoke.isPending ? 'Revoking…' : 'Revoke phone'}
            </Button>
          </>
        }
      >
        <div className="flex flex-col gap-2">
          <Label htmlFor={`revoke-${device.id}`}>Reason (recorded on the ledger)</Label>
          <Input
            id={`revoke-${device.id}`}
            value={reason}
            onChange={(e) => setReason(e.target.value)}
            placeholder="e.g. Phone reported lost"
          />
        </div>
        {error && (
          <p
            role="alert"
            className="rounded-input border border-state-mismatch px-3 py-2 text-body-s"
          >
            {error}
          </p>
        )}
      </DialogContent>
    </Dialog>
  );
}

export function DevicesTable({ devices }: { devices: Device[] }) {
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-left text-body-s">
        <caption className="sr-only">Enrolled capture phones</caption>
        <thead>
          <tr className="border-b border-line-subtle">
            {['Officer', 'Phone', 'Key', 'Status', 'Enrolled', ''].map((h) => (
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
          {devices.map((d) => (
            <tr key={d.id} className="border-b border-line-subtle last:border-0">
              <td className="px-4 py-3 font-medium text-text-primary">{d.userName}</td>
              <td className="px-4 py-3">
                <span className="flex flex-col">
                  <span>{d.model}</span>
                  <span className="font-mono text-caption text-text-secondary">{d.platform}</span>
                </span>
              </td>
              <td className="px-4 py-3">
                <span className="flex flex-col">
                  <span>{LEVEL_LABEL[d.securityLevel]}</span>
                  <span
                    title={d.attestationNote}
                    className="inline-flex items-center gap-1.5 text-caption text-text-secondary"
                  >
                    <span
                      aria-hidden
                      className={cn(
                        'size-1.5 rounded-full',
                        ATTESTATION[d.attestationState ?? 'UNCHECKED'].dot,
                      )}
                    />
                    {ATTESTATION[d.attestationState ?? 'UNCHECKED'].label}
                  </span>
                </span>
              </td>
              <td className="px-4 py-3">
                <span className="inline-flex items-center gap-2">
                  <span aria-hidden className={cn('size-2 rounded-full', STATUS[d.status].dot)} />
                  {STATUS[d.status].label}
                </span>
                {d.revokedReason && (
                  <span className="block text-caption text-text-secondary">{d.revokedReason}</span>
                )}
              </td>
              <td className="px-4 py-3 tabular">{formatInstant(d.createdAt)}</td>
              <td className="px-4 py-3 text-right">
                {d.status !== 'REVOKED' && <RevokeButton device={d} />}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export function DevicesSection() {
  const devices = useListDevices();
  return (
    <section aria-label="Capture phones" className="raised rounded-card border border-line-subtle">
      {devices.isPending ? (
        <div aria-busy="true" aria-label="Loading phones" className="flex flex-col gap-3 p-4">
          {[0, 1, 2].map((i) => (
            <div key={i} className="h-10 animate-pulse rounded-input bg-bg-overlay" />
          ))}
        </div>
      ) : devices.isError ? (
        <EmptyState
          title={devices.error instanceof TypeError ? 'You’re offline' : 'Couldn’t load phones'}
          body={errorMessage(devices.error)}
          action={
            <Button variant="secondary" onClick={() => void devices.refetch()}>
              Try again
            </Button>
          }
        />
      ) : devices.data.items.length === 0 ? (
        <EmptyState
          title="No phones enrolled"
          body="Issue an enrolment code to an officer; their captures are then signed on the phone."
        />
      ) : (
        <DevicesTable devices={devices.data.items} />
      )}
    </section>
  );
}
