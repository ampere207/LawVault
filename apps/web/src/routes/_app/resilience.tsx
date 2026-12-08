import { createFileRoute } from '@tanstack/react-router';
import { PageHeader } from '@/components/layout/PageHeader';
import { hasRole, useSession } from '@/features/auth/session';
import { ResiliencePanel } from '@/features/resilience/ResiliencePanel';

export const Route = createFileRoute('/_app/resilience')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  return (
    <>
      <PageHeader eyebrow="Operations" title="Storage health">
        Every encrypted copy is checked for presence and, less often, for its hash. A store that
        does not answer, an object that is gone and bytes that no longer match are reported
        separately. A bad copy is restored only from a verified one, with a second supervisor's
        approval, and the restore is recorded on the ledger.
      </PageHeader>
      <ResiliencePanel
        canOperate={hasRole(user, 'SUPERVISOR', 'SYSTEM_ADMIN')}
        canApprove={hasRole(user, 'SUPERVISOR')}
        userId={user?.id ?? null}
      />
    </>
  );
}
