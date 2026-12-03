import { useListCases } from '@lawvault/api-client-ts';
import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { hasRole, useSession } from '@/features/auth/session';
import { CasesTable } from '@/features/cases/CasesTable';
import { CreateCaseDialog } from '@/features/cases/CreateCaseDialog';
import { Loading, ProblemState } from '@/features/cases/states';

export const Route = createFileRoute('/_app/cases/')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  const canCreate = hasRole(user, 'INVESTIGATOR', 'SUPERVISOR');
  const isAdminOnly = hasRole(user, 'SYSTEM_ADMIN') && (user?.roles.length ?? 0) === 1;
  const cases = useListCases({ query: { enabled: !isAdminOnly } });

  return (
    <>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <PageHeader eyebrow="Workspace" title="Cases">
          Cases you are a member of. Evidence, members and integrity live inside each case.
        </PageHeader>
        {canCreate && <CreateCaseDialog />}
      </div>
      <section aria-label="Cases" className="raised rounded-card border border-line-subtle">
        {isAdminOnly ? (
          <EmptyState
            title="Not available to administrators"
            body="System administrators manage accounts but never see case data (separation of duties)."
          />
        ) : cases.isPending ? (
          <Loading label="Loading cases" />
        ) : cases.isError ? (
          <ProblemState
            error={cases.error}
            what="your cases"
            onRetry={() => void cases.refetch()}
          />
        ) : cases.data.items.length === 0 ? (
          <EmptyState
            title="No cases yet"
            body={
              canCreate
                ? 'Open a case to start adding evidence.'
                : 'You will see a case here when its lead adds you.'
            }
            action={canCreate ? <CreateCaseDialog /> : undefined}
          />
        ) : (
          <CasesTable cases={cases.data.items} />
        )}
      </section>
    </>
  );
}
