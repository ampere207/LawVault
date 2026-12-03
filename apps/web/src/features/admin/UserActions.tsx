import {
  getAdminListUsersQueryKey,
  useAdminRevokeUserSessions,
  useAdminUpdateUser,
  type UserSummary,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Ban, LogOut, MoreHorizontal, RotateCcw } from 'lucide-react';
import { useState } from 'react';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent } from '@/components/ui/dialog';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import { errorMessage } from '@/features/auth/errors';
import { useSession } from '@/features/auth/session';

type Action = 'suspend' | 'reactivate' | 'revoke';

const COPY: Record<
  Action,
  { title: (n: string) => string; body: string; confirm: string; busy: string }
> = {
  suspend: {
    title: (n) => `Suspend ${n}?`,
    body: 'They are signed out on every device and can’t sign in until an admin reactivates the account. Their records and history are kept.',
    confirm: 'Suspend',
    busy: 'Suspending…',
  },
  reactivate: {
    title: (n) => `Reactivate ${n}?`,
    body: 'They can sign in again with their password and authenticator app.',
    confirm: 'Reactivate',
    busy: 'Reactivating…',
  },
  revoke: {
    title: (n) => `Sign ${n} out everywhere?`,
    body: 'Every active session for this user ends now. They can sign in again straight away.',
    confirm: 'Sign out everywhere',
    busy: 'Signing out…',
  },
};

/** Row actions. Nothing changes on screen until the server confirms (no optimistic updates, CLAUDE.md §5). */
export function UserActions({ user }: { user: UserSummary }) {
  const me = useSession((s) => s.user);
  const queryClient = useQueryClient();
  const [action, setAction] = useState<Action | null>(null);
  const [error, setError] = useState<string | null>(null);
  const update = useAdminUpdateUser();
  const revoke = useAdminRevokeUserSessions();
  const isSelf = me?.id === user.id;
  const pending = update.isPending || revoke.isPending;

  const open = (a: Action) => {
    setError(null);
    setAction(a);
  };

  const run = async () => {
    if (!action) return;
    setError(null);
    try {
      if (action === 'revoke') await revoke.mutateAsync({ id: user.id });
      else
        await update.mutateAsync({
          id: user.id,
          data: { status: action === 'suspend' ? 'SUSPENDED' : 'ACTIVE' },
        });
      await queryClient.invalidateQueries({ queryKey: getAdminListUsersQueryKey() });
      setAction(null);
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  const copy = action ? COPY[action] : null;

  return (
    <>
      <DropdownMenu>
        <DropdownMenuTrigger asChild>
          <Button variant="ghost" size="icon" aria-label={`Actions for ${user.name}`}>
            <MoreHorizontal aria-hidden />
          </Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end">
          {user.status === 'ACTIVE' ? (
            <DropdownMenuItem disabled={isSelf} onSelect={() => open('suspend')}>
              <Ban aria-hidden /> Suspend{isSelf ? ' (not yourself)' : ''}
            </DropdownMenuItem>
          ) : user.status === 'SUSPENDED' ? (
            <DropdownMenuItem onSelect={() => open('reactivate')}>
              <RotateCcw aria-hidden /> Reactivate
            </DropdownMenuItem>
          ) : null}
          <DropdownMenuItem onSelect={() => open('revoke')}>
            <LogOut aria-hidden /> Sign out everywhere
          </DropdownMenuItem>
        </DropdownMenuContent>
      </DropdownMenu>

      <Dialog open={action !== null} onOpenChange={(o) => !o && !pending && setAction(null)}>
        {copy && (
          <DialogContent
            title={copy.title(user.name)}
            description={copy.body}
            footer={
              <>
                <Button variant="ghost" onClick={() => setAction(null)} disabled={pending}>
                  Cancel
                </Button>
                <Button
                  variant={action === 'reactivate' ? 'primary' : 'danger'}
                  onClick={() => void run()}
                  disabled={pending}
                >
                  {pending ? copy.busy : copy.confirm}
                </Button>
              </>
            }
          >
            {error && (
              <p
                role="alert"
                className="rounded-input border border-state-mismatch px-3 py-2 text-body-s"
              >
                {error}
              </p>
            )}
          </DialogContent>
        )}
      </Dialog>
    </>
  );
}
