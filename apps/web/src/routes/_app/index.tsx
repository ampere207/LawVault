import { createFileRoute } from '@tanstack/react-router';
import { Bell, FolderKanban, Stamp } from 'lucide-react';
import type { ReactNode } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { HomeAlerts } from '@/features/alerts/AlertsPanel';
import { hasRole, useSession } from '@/features/auth/session';

export const Route = createFileRoute('/_app/')({ component: Home });

function Panel({ title, icon, children }: { title: string; icon: ReactNode; children: ReactNode }) {
  return (
    <section className="raised flex flex-col rounded-card border border-line-subtle">
      <header className="flex items-center gap-2 border-b border-line-subtle px-5 py-3.5">
        <span className="text-text-secondary [&_svg]:size-4">{icon}</span>
        <h2 className="text-heading font-semibold">{title}</h2>
      </header>
      {children}
    </section>
  );
}

function Home() {
  const user = useSession((s) => s.user);
  return (
    <>
      <PageHeader eyebrow="Investigator workspace" title="Good day.">
        Your cases, approvals waiting on you, and recent custody activity appear here once evidence
        is registered.
      </PageHeader>
      <div className="grid grid-cols-1 gap-6 xl:grid-cols-3">
        <div className="xl:col-span-2">
          <Panel title="My cases" icon={<FolderKanban />}>
            <EmptyState
              title="No cases yet"
              body="Cases, membership and evidence upload arrive in milestone P1.2. Nothing here is mocked: this list fills from the ledger-backed API."
            />
          </Panel>
        </div>
        <div className="flex flex-col gap-6">
          <Panel title="Approvals waiting" icon={<Stamp />}>
            <p className="px-5 py-6 text-body-s text-text-secondary">
              No requests need your decision.
            </p>
          </Panel>
          <Panel title="Alerts" icon={<Bell />}>
            <HomeAlerts enabled={hasRole(user, 'SUPERVISOR', 'SYSTEM_ADMIN', 'INVESTIGATOR')} />
          </Panel>
        </div>
      </div>
    </>
  );
}
