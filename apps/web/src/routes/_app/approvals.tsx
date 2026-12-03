import { createFileRoute } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';

export const Route = createFileRoute('/_app/approvals')({ component: Page });

function Page() {
  return (
    <>
      <PageHeader eyebrow="Inbox" title="Approvals" />
      <div className="raised rounded-card border border-line-subtle">
        <EmptyState
          title="Arrives in P3.1"
          body="Two-person approvals for transfers, exports, sealed views and disposition. You can never approve your own request."
        />
      </div>
    </>
  );
}
