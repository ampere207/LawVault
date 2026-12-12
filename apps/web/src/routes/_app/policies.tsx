import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { ApprovalPoliciesPanel } from '@/features/admin/ApprovalPoliciesPanel';
import { hasRole, useSession } from '@/features/auth/session';

export const Route = createFileRoute('/_app/policies')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  const canView = hasRole(user, 'SUPERVISOR', 'SYSTEM_ADMIN');
  const canEdit = hasRole(user, 'SYSTEM_ADMIN');
  return (
    <>
      <PageHeader eyebrow="Governance" title="Approval policies">
        How many distinct supervisors must approve each sensitive action, and how long a request
        stays open. The chaincode enforces a minimum that no policy can lower.
        {canView && !canEdit && ' Read-only: system administrators change these.'}
      </PageHeader>
      {canView ? (
        <ApprovalPoliciesPanel canEdit={canEdit} />
      ) : (
        <div className="raised rounded-card border border-line-subtle">
          <EmptyState
            title="Supervisors and administrators only"
            body="Approval policies are visible to supervisors and system administrators."
          />
        </div>
      )}
    </>
  );
}
