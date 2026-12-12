import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { AuditBatchesPanel } from '@/features/audit/AuditBatchesPanel';
import { hasRole, useSession } from '@/features/auth/session';

export const Route = createFileRoute('/_app/audit')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  return (
    <>
      <PageHeader eyebrow="System" title="Audit log batches">
        The audit log is hash-chained. Runs of it are cut into batches whose Merkle root is recorded
        on the ledger and then anchored publicly. Verifying a batch shows its events have not
        changed since it was cut; it does not show that what they record was right.
      </PageHeader>
      {hasRole(user, 'SYSTEM_ADMIN') ? (
        <AuditBatchesPanel />
      ) : (
        <div className="raised rounded-card border border-line-subtle">
          <EmptyState title="Admins only" body="Audit batches are for system administrators." />
        </div>
      )}
    </>
  );
}
