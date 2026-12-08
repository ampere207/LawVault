import { createFileRoute } from '@tanstack/react-router';
import { PageHeader } from '@/components/layout/PageHeader';
import { AnchorsPanel } from '@/features/anchors/AnchorsPanel';
import { hasRole, useSession } from '@/features/auth/session';

export const Route = createFileRoute('/_app/anchors')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  return (
    <>
      <PageHeader eyebrow="External verification" title="Public anchors">
        Each batch publishes the Merkle root of recent ledger events outside the consortium, so
        anyone can check an inclusion proof from the verify portal. A root shows the events existed
        when it was anchored; it says nothing about whether evidence content is true.
      </PageHeader>
      <AnchorsPanel canRun={hasRole(user, 'SUPERVISOR', 'SYSTEM_ADMIN')} />
    </>
  );
}
