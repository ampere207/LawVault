import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';

export const Route = createFileRoute('/_app/alerts')({ component: Page });

function Page() {
  return (
    <>
      <PageHeader eyebrow="Inbox" title="Alerts" />
      <div className="raised rounded-card border border-line-subtle">
        <EmptyState
          title="Arrives in P1.4"
          body="Integrity mismatches, storage outages and access alerts — each with its own distinct state."
        />
      </div>
    </>
  );
}
