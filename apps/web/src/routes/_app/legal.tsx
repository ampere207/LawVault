import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';

export const Route = createFileRoute('/_app/legal')({ component: Page });

function Page() {
  return (
    <>
      <PageHeader eyebrow="Reference" title="Legal" />
      <div className="raised rounded-card border border-line-subtle">
        <EmptyState
          title="Arrives in P3.3"
          body="BNS, BNSS and BSA section search with exact citations from the versioned corpus. A review aid, not legal advice."
        />
      </div>
    </>
  );
}
