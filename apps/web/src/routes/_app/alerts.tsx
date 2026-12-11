import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { hasRole, useSession } from '@/features/auth/session';
import { AlertsPanel } from '@/features/alerts/AlertsPanel';

export const Route = createFileRoute('/_app/alerts')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  const oversight = hasRole(user, 'SUPERVISOR', 'SYSTEM_ADMIN');
  const recipient = oversight || hasRole(user, 'INVESTIGATOR');
  return (
    <>
      <PageHeader eyebrow="Inbox" title="Alerts">
        Integrity failures, storage problems, approvals and transfers left waiting, ledger
        mismatches, repeated denied requests and unusual access patterns. Case leads see the alerts
        of their cases. An access alert is a prompt for a supervisor to look, not a finding about
        the person; it is never shown to the person it is about.
      </PageHeader>
      {recipient ? (
        <AlertsPanel canRun={oversight} canReview={hasRole(user, 'SUPERVISOR')} />
      ) : (
        <div className="raised rounded-card border border-line-subtle">
          <EmptyState
            title="Alerts go to supervisors and case leads"
            body="Supervisors and system administrators receive integrity, storage and access alerts; case leads receive the integrity and custody alerts of their cases."
          />
        </div>
      )}
    </>
  );
}
