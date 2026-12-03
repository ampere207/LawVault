import { useGetCustodyInbox, type CustodyInboxItem } from '@lawvault/api-client-ts';
import { createFileRoute, Link } from '@tanstack/react-router';
import { EmptyState } from '@/components/ds/EmptyState';
import { IntegritySeal } from '@/components/ds/IntegritySeal';
import { OrgChip } from '@/components/ds/OrgChip';
import { PageHeader } from '@/components/layout/PageHeader';
import { hasRole, useSession } from '@/features/auth/session';
import { Loading, ProblemState } from '@/features/cases/states';
import { ORG_NAME } from '@/features/custody/CustodyPanel';
import { formatBytes } from '@/lib/format';

export const Route = createFileRoute('/_app/custody/')({ component: Page });

function Page() {
  const user = useSession((s) => s.user);
  const isAdminOnly = hasRole(user, 'SYSTEM_ADMIN') && (user?.roles.length ?? 0) === 1;
  const inbox = useGetCustodyInbox({ query: { enabled: !isAdminOnly } });
  return (
    <>
      <PageHeader eyebrow="Workspace" title="Custody">
        Transfers waiting for you and the evidence you hold. Nothing changes until the ledger
        records it.
      </PageHeader>
      {isAdminOnly ? (
        <section aria-label="Custody" className="raised rounded-card border border-line-subtle">
          <EmptyState
            title="Not available to administrators"
            body="System administrators never hold evidence (separation of duties)."
          />
        </section>
      ) : inbox.isPending ? (
        <section aria-label="Custody" className="raised rounded-card border border-line-subtle">
          <Loading label="Loading custody" />
        </section>
      ) : inbox.isError ? (
        <section aria-label="Custody" className="raised rounded-card border border-line-subtle">
          <ProblemState
            error={inbox.error}
            what="your custody inbox"
            onRetry={() => void inbox.refetch()}
          />
        </section>
      ) : (
        <>
          <List
            title="Waiting for you"
            empty="Nothing is waiting for your acceptance."
            items={inbox.data.incoming}
          />
          <List
            title="You hold"
            empty="You do not hold any evidence right now."
            items={inbox.data.holding}
          />
        </>
      )}
    </>
  );
}

function List({
  title,
  empty,
  items,
}: {
  title: string;
  empty: string;
  items: CustodyInboxItem[];
}) {
  const id = title.toLowerCase().replaceAll(' ', '-');
  return (
    <section
      aria-labelledby={id}
      className="raised flex flex-col gap-3 rounded-card border border-line-subtle p-4"
    >
      <h2 id={id} className="text-heading font-semibold">
        {title} <span className="text-text-secondary">({items.length})</span>
      </h2>
      {items.length === 0 ? (
        <p className="text-body-s text-text-secondary">{empty}</p>
      ) : (
        <ul className="flex flex-col divide-y divide-line-subtle">
          {items.map(({ evidence: e, caseCode, pending }) => (
            <li key={e.id} className="flex flex-wrap items-center justify-between gap-3 py-3">
              <Link
                to="/evidence/$evidenceId"
                params={{ evidenceId: e.id }}
                className="flex flex-col rounded-input focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none"
              >
                <span className="font-mono text-caption text-text-secondary">
                  {e.code} · {caseCode}
                </span>
                <span className="font-medium text-text-primary hover:underline">{e.title}</span>
              </Link>
              <span className="flex items-center gap-3 text-body-s text-text-secondary">
                {pending?.fromOrg && <span>from {ORG_NAME[pending.fromOrg]}</span>}
                {formatBytes(e.sizeBytes)}
                {e.holderOrg && <OrgChip org={e.holderOrg} />}
                <IntegritySeal state={e.integrity} size="sm" />
              </span>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
