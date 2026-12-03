import { useAdminListUsers } from '@lawvault/api-client-ts';
import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { Button } from '@/components/ui/button';
import { CreateUserDialog } from '@/features/admin/CreateUserDialog';
import { UsersTable } from '@/features/admin/UsersTable';
import { errorMessage } from '@/features/auth/errors';
import { hasRole, useSession } from '@/features/auth/session';

export const Route = createFileRoute('/_app/admin')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  if (!hasRole(user, 'SYSTEM_ADMIN'))
    return (
      <>
        <PageHeader eyebrow="System" title="Admin" />
        <div className="raised rounded-card border border-line-subtle">
          <EmptyState
            title="Admins only"
            body="This area is for system administrators. Ask your administrator if you need an account changed."
          />
        </div>
      </>
    );
  return <Users />;
}

function Users() {
  const users = useAdminListUsers();

  return (
    <>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <PageHeader eyebrow="System" title="Users">
          Accounts, roles and sessions. Admins cannot read evidence content (separation of duties).
        </PageHeader>
        <CreateUserDialog />
      </div>
      <section aria-label="Users" className="raised rounded-card border border-line-subtle">
        {users.isPending ? (
          <div aria-busy="true" aria-label="Loading users" className="flex flex-col gap-3 p-4">
            {[0, 1, 2, 3].map((i) => (
              <div key={i} className="h-10 animate-pulse rounded-input bg-bg-overlay" />
            ))}
          </div>
        ) : users.isError ? (
          <EmptyState
            title={users.error instanceof TypeError ? 'You’re offline' : 'Couldn’t load users'}
            body={errorMessage(users.error)}
            action={
              <Button variant="secondary" onClick={() => void users.refetch()}>
                Try again
              </Button>
            }
          />
        ) : users.data.items.length === 0 ? (
          <EmptyState title="No users yet" body="Create the first account for each organisation." />
        ) : (
          <UsersTable users={users.data.items} />
        )}
      </section>
    </>
  );
}
