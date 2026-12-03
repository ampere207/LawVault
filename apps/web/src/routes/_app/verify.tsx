import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';

export const Route = createFileRoute('/_app/verify')({ component: Page });

function Page() {
  return (
    <>
      <PageHeader eyebrow="Integrity" title="Verify" />
      <div className="raised rounded-card border border-line-subtle">
        <EmptyState
          title="Arrives in P1.5"
          body="Drop a file to re-hash it in your browser and compare it with the ledger record. The file never leaves your device."
        />
      </div>
    </>
  );
}
