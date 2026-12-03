import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';

export const Route = createFileRoute('/_app/cases')({ component: Page });

function Page() {
  return (
    <>
      <PageHeader eyebrow="Workspace" title="Cases" />
      <div className="raised rounded-card border border-line-subtle">
        <EmptyState
          title="Arrives in P1.2"
          body="Case list with filters, membership and the case workspace tabs (Overview, Evidence, Timeline, Map, Graph…)."
        />
      </div>
    </>
  );
}
