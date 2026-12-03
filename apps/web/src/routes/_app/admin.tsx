import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';

export const Route = createFileRoute('/_app/admin')({ component: Page });

function Page() {
  return (
    <>
      <PageHeader eyebrow="System" title="Admin" />
      <div className="raised rounded-card border border-line-subtle">
        <EmptyState
          title="Arrives in P1.1"
          body="Users, devices, organisations and system health. Admins cannot read evidence content (separation of duties)."
        />
      </div>
    </>
  );
}
