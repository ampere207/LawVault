import {
  getListCaseEvidenceQueryKey,
  listCaseEvidence,
  useGetCase,
  type CaseDetail,
  type ListCaseEvidenceParams,
  type MediaType,
} from '@lawvault/api-client-ts';
import { useInfiniteQuery } from '@tanstack/react-query';
import { createFileRoute, Link } from '@tanstack/react-router';
import { Search } from 'lucide-react';
import { Tabs } from 'radix-ui';
import { useDeferredValue, useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { EvidenceCard } from '@/components/ds/EvidenceCard';
import { OrgChip } from '@/components/ds/OrgChip';
import { PageHeader } from '@/components/layout/PageHeader';
import { Button } from '@/components/ui/button';
import { Input, Label } from '@/components/ui/input';
import { CASE_ROLE, CASE_STATUS, SENSITIVITY, toCard } from '@/features/cases/labels';
import { MembersPanel } from '@/features/cases/MembersPanel';
import { AnomaliesPanel } from '@/features/anomalies/AnomaliesPanel';
import { CorrelationPanel } from '@/features/correlation/CorrelationPanel';
import { GraphPanel } from '@/features/graph/GraphPanel';
import { MapPanel } from '@/features/map/MapPanel';
import { TasksPanel } from '@/features/map/TasksPanel';
import { CompliancePanel } from '@/features/legal/CompliancePanel';
import { DossierPanel } from '@/features/dossier/DossierPanel';
import { SuggestPanel } from '@/features/legal/SuggestPanel';
import { Loading, ProblemState } from '@/features/cases/states';
import { UploadPanel } from '@/features/evidence/UploadPanel';

export const Route = createFileRoute('/_app/cases/$caseId')({ component: Page });

function Page() {
  const { caseId } = Route.useParams();
  const c = useGetCase(caseId);
  if (c.isPending)
    return (
      <section aria-label="Case" className="raised rounded-card border border-line-subtle">
        <Loading label="Loading case" />
      </section>
    );
  if (c.isError)
    return (
      <section aria-label="Case" className="raised rounded-card border border-line-subtle">
        <ProblemState error={c.error} what="this case" onRetry={() => void c.refetch()} />
      </section>
    );
  return <Workspace c={c.data} />;
}

const tab =
  'shrink-0 whitespace-nowrap border-b-2 border-transparent px-1 pb-2 text-body text-text-secondary data-[state=active]:border-brand-brass data-[state=active]:text-text-primary focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-brand-brass/40 rounded-t-input';

function Workspace({ c }: { c: CaseDetail }) {
  return (
    <>
      <div className="flex flex-col gap-3">
        <Link to="/cases" className="text-body-s text-text-secondary hover:text-text-primary">
          ← All cases
        </Link>
        <PageHeader eyebrow={c.code} title={c.title}>
          {c.description ?? undefined}
        </PageHeader>
        <dl className="flex flex-wrap gap-x-6 gap-y-2 text-body-s">
          <Fact label="Status">{CASE_STATUS[c.status]}</Fact>
          <Fact label="Police station">{c.policeStation}</Fact>
          {c.firNumber && <Fact label="FIR">{c.firNumber}</Fact>}
          <Fact label="Sensitivity">{SENSITIVITY[c.sensitivity]}</Fact>
          <Fact label="Lead">
            <span className="inline-flex items-center gap-2">
              {c.lead.name} <OrgChip org={c.lead.org} />
            </span>
          </Fact>
          <Fact label="Your role">{c.myRole ? CASE_ROLE[c.myRole] : 'Supervising'}</Fact>
          {c.offenceSections.length > 0 && (
            <Fact label="Offence sections (as entered)">{c.offenceSections.join(', ')}</Fact>
          )}
        </dl>
      </div>
      <Tabs.Root defaultValue="evidence" className="flex flex-col gap-4">
        <Tabs.List
          aria-label="Case sections"
          className="flex gap-6 overflow-x-auto border-b border-line-subtle [scrollbar-width:thin]"
        >
          <Tabs.Trigger value="evidence" className={tab}>
            Evidence ({c.evidenceCount})
          </Tabs.Trigger>
          <Tabs.Trigger value="map" className={tab}>
            Map
          </Tabs.Trigger>
          <Tabs.Trigger value="tasks" className={tab}>
            Tasks
          </Tabs.Trigger>
          <Tabs.Trigger value="legal" className={tab}>
            Legal
          </Tabs.Trigger>
          {c.can.viewCompliance && (
            <Tabs.Trigger value="compliance" className={tab}>
              Compliance
            </Tabs.Trigger>
          )}
          {c.can.viewCompliance && (
            <Tabs.Trigger value="dossier" className={tab}>
              Dossier
            </Tabs.Trigger>
          )}
          <Tabs.Trigger value="correlations" className={tab}>
            Correlations
          </Tabs.Trigger>
          <Tabs.Trigger value="graph" className={tab}>
            Graph
          </Tabs.Trigger>
          <Tabs.Trigger value="flags" className={tab}>
            Screening flags
          </Tabs.Trigger>
          <Tabs.Trigger value="members" className={tab}>
            Members
          </Tabs.Trigger>
        </Tabs.List>
        <Tabs.Content value="evidence" className="flex flex-col gap-4 focus-visible:outline-none">
          {c.can.upload && <UploadPanel caseId={c.id} />}
          <EvidenceBrowser caseId={c.id} canUpload={c.can.upload} />
        </Tabs.Content>
        <Tabs.Content value="map" className="focus-visible:outline-none">
          <MapPanel caseId={c.id} />
        </Tabs.Content>
        <Tabs.Content value="tasks" className="focus-visible:outline-none">
          <TasksPanel caseId={c.id} />
        </Tabs.Content>
        <Tabs.Content value="legal" className="focus-visible:outline-none">
          <SuggestPanel caseId={c.id} />
        </Tabs.Content>
        {c.can.viewCompliance && (
          <Tabs.Content value="compliance" className="focus-visible:outline-none">
            <CompliancePanel caseId={c.id} />
          </Tabs.Content>
        )}
        {c.can.viewCompliance && (
          <Tabs.Content value="dossier" className="focus-visible:outline-none">
            <DossierPanel caseId={c.id} canGenerate={c.can.generateDossier} />
          </Tabs.Content>
        )}
        <Tabs.Content value="correlations" className="focus-visible:outline-none">
          <CorrelationPanel caseId={c.id} />
        </Tabs.Content>
        <Tabs.Content value="graph" className="focus-visible:outline-none">
          <GraphPanel caseId={c.id} />
        </Tabs.Content>
        <Tabs.Content value="flags" className="focus-visible:outline-none">
          <AnomaliesPanel caseId={c.id} />
        </Tabs.Content>
        <Tabs.Content value="members" className="raised rounded-card border border-line-subtle">
          <MembersPanel c={c} />
        </Tabs.Content>
      </Tabs.Root>
    </>
  );
}

function Fact({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col">
      <dt className="text-caption text-text-secondary">{label}</dt>
      <dd className="text-text-primary">{children}</dd>
    </div>
  );
}

const TYPES: Array<[MediaType | '', string]> = [
  ['', 'All types'],
  ['IMAGE', 'Images'],
  ['VIDEO', 'Video'],
  ['AUDIO', 'Audio'],
  ['DOCUMENT', 'Documents'],
  ['OTHER', 'Other'],
];

function EvidenceBrowser({ caseId, canUpload }: { caseId: string; canUpload: boolean }) {
  const [q, setQ] = useState('');
  const [type, setType] = useState<MediaType | ''>('');
  const query = useDeferredValue(q.trim());
  const params: ListCaseEvidenceParams = {
    ...(query ? { q: query } : {}),
    ...(type ? { type } : {}),
  };
  const list = useInfiniteQuery({
    queryKey: [...getListCaseEvidenceQueryKey(caseId, params), 'pages'],
    queryFn: ({ pageParam }) =>
      listCaseEvidence(caseId, { ...params, ...(pageParam ? { cursor: pageParam } : {}) }),
    initialPageParam: '',
    getNextPageParam: (last) => last.nextCursor ?? undefined,
  });
  const items = list.data?.pages.flatMap((p) => p.items) ?? [];
  const filtered = !!(query || type);

  return (
    <section
      aria-label="Evidence"
      className="raised flex flex-col gap-4 rounded-card border border-line-subtle p-4"
    >
      <h2 className="sr-only">Evidence</h2>
      <div className="flex flex-wrap items-end gap-3">
        <div className="flex min-w-60 flex-1 flex-col gap-1.5">
          <Label htmlFor="ev-q">Search</Label>
          <div className="relative">
            <Search aria-hidden className="absolute top-3.5 left-3 size-4 text-text-tertiary" />
            <Input
              id="ev-q"
              className="pl-9"
              placeholder="Title, code or file name"
              value={q}
              onChange={(e) => setQ(e.target.value)}
            />
          </div>
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="ev-type">Type</Label>
          <select
            id="ev-type"
            value={type}
            onChange={(e) => setType(e.target.value as MediaType | '')}
            className="h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
          >
            {TYPES.map(([v, l]) => (
              <option key={v} value={v}>
                {l}
              </option>
            ))}
          </select>
        </div>
      </div>
      {list.isPending ? (
        <Loading label="Loading evidence" rows={3} />
      ) : list.isError ? (
        <ProblemState
          error={list.error}
          what="this case’s evidence"
          onRetry={() => void list.refetch()}
        />
      ) : items.length === 0 ? (
        <EmptyState
          title={filtered ? 'Nothing matches' : 'No evidence yet'}
          body={
            filtered
              ? 'Try a different search or type.'
              : canUpload
                ? 'Drop files above to add the first item.'
                : 'Evidence added by case members appears here.'
          }
        />
      ) : (
        <>
          <ul className="grid grid-cols-[repeat(auto-fill,minmax(18rem,1fr))] gap-4">
            {items.map((e) => (
              <li key={e.id}>
                <Link
                  to="/evidence/$evidenceId"
                  params={{ evidenceId: e.id }}
                  className="block rounded-card focus-visible:ring-2 focus-visible:ring-brand-brass/40 focus-visible:outline-none"
                >
                  <EvidenceCard evidence={toCard(e)} className="w-full" />
                </Link>
              </li>
            ))}
          </ul>
          {list.hasNextPage && (
            <Button
              variant="secondary"
              className="self-center"
              disabled={list.isFetchingNextPage}
              onClick={() => void list.fetchNextPage()}
            >
              {list.isFetchingNextPage ? 'Loading…' : 'Load more'}
            </Button>
          )}
        </>
      )}
    </section>
  );
}
