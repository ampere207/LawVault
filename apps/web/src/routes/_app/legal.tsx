import {
  useListLegalSources,
  useMapLegacySection,
  useSearchLegal,
  type LegalHit,
} from '@lawvault/api-client-ts';
import { createFileRoute } from '@tanstack/react-router';
import { Search } from 'lucide-react';
import { useDeferredValue, useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { PageHeader } from '@/components/layout/PageHeader';
import { Button } from '@/components/ui/button';
import { Input, Label } from '@/components/ui/input';
import { Loading, ProblemState } from '@/features/cases/states';
import { HitList, SectionView } from '@/features/legal/LegalHits';

export const Route = createFileRoute('/_app/legal')({ component: Page });

const ACTS = ['', 'BNS', 'BNSS', 'BSA', 'IPC', 'CRPC', 'IEA'] as const;

function Page() {
  const [q, setQ] = useState('');
  const [act, setAct] = useState<(typeof ACTS)[number]>('');
  const [open, setOpen] = useState<{ act: string; section: string } | null>(null);
  const query = useDeferredValue(q.trim());
  const search = useSearchLegal(
    { q: query, ...(act ? { act } : {}), limit: 20 },
    { query: { enabled: query.length >= 2 } },
  );
  const sources = useListLegalSources();
  const corpusEmpty = sources.data ? sources.data.items.every((s) => s.sectionCount === 0) : false;

  return (
    <>
      <PageHeader eyebrow="Reference" title="Legal" />
      <p className="mb-4 max-w-prose text-body-s text-text-secondary">
        Search the stored official text of BNS, BNSS and BSA (and the older IPC, CrPC and Evidence
        Act for mapping). Every result is quoted from an ingested, hash-checked source. A review
        aid, not legal advice.
      </p>
      {corpusEmpty && (
        <div className="mb-4 rounded-card border border-dashed border-line-strong p-4 hatched text-body-s">
          No official text has been loaded yet. An administrator registers the downloaded Acts in{' '}
          <span className="font-mono">docs/legal/sources.yaml</span> and runs{' '}
          <span className="font-mono">make legal-ingest</span>.
        </div>
      )}
      <div className="grid gap-4 xl:grid-cols-[1fr_28rem]">
        <section className="raised flex flex-col rounded-card border border-line-subtle">
          <div className="flex flex-wrap items-end gap-3 border-b border-line-subtle p-4">
            <div className="flex min-w-60 flex-1 flex-col gap-1.5">
              <Label htmlFor="legal-q">Words or a citation</Label>
              <div className="relative">
                <Search aria-hidden className="absolute top-3.5 left-3 size-4 text-text-tertiary" />
                <Input
                  id="legal-q"
                  className="pl-9"
                  placeholder="e.g. BNS 303(2) or theft of a mobile phone"
                  value={q}
                  onChange={(e) => setQ(e.target.value)}
                />
              </div>
            </div>
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="legal-act">Act</Label>
              <select
                id="legal-act"
                value={act}
                onChange={(e) => setAct(e.target.value as (typeof ACTS)[number])}
                className="h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
              >
                {ACTS.map((a) => (
                  <option key={a} value={a}>
                    {a || 'All Acts'}
                  </option>
                ))}
              </select>
            </div>
          </div>
          {query.length < 2 ? (
            <EmptyState
              title="Search the corpus"
              body="Type words describing the facts, or a citation like BSA 63."
            />
          ) : search.isPending ? (
            <div className="p-4">
              <Loading label="Searching" rows={3} />
            </div>
          ) : search.isError ? (
            <ProblemState
              error={search.error}
              what="search results"
              onRetry={() => void search.refetch()}
            />
          ) : search.data.items.length === 0 ? (
            <EmptyState
              title="No matching section"
              body="Nothing in the stored text matches. Try other words."
            />
          ) : (
            <HitList
              hits={search.data.items}
              onOpen={(h: LegalHit) => setOpen({ act: h.act, section: h.section })}
            />
          )}
        </section>
        <aside className="flex flex-col gap-4">
          <section className="raised rounded-card border border-line-subtle p-4">
            {open ? (
              <SectionView act={open.act} section={open.section} />
            ) : (
              <p className="text-body-s text-text-secondary">
                Open a citation to read the whole section with its source.
              </p>
            )}
          </section>
          <OldToNew onOpen={setOpen} />
          <Sources />
        </aside>
      </div>
    </>
  );
}

function OldToNew({ onOpen }: { onOpen: (s: { act: string; section: string }) => void }) {
  const [act, setAct] = useState('IPC');
  const [num, setNum] = useState('');
  const [asked, setAsked] = useState<string | null>(null);
  const map = useMapLegacySection({ old: asked ?? 'IPC-1' }, { query: { enabled: !!asked } });
  return (
    <section
      aria-label="Old to new"
      className="raised flex flex-col gap-3 rounded-card border border-line-subtle p-4"
    >
      <h2 className="font-semibold">Old → new section</h2>
      <form
        className="flex items-end gap-2"
        onSubmit={(e) => {
          e.preventDefault();
          if (/^\d{1,3}[A-Za-z]{0,3}$/.test(num.trim()))
            setAsked(`${act}-${num.trim().toUpperCase()}`);
        }}
      >
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="old-act">Old Act</Label>
          <select
            id="old-act"
            value={act}
            onChange={(e) => setAct(e.target.value)}
            className="h-11 rounded-input border border-line-strong bg-bg-sunken px-3 text-body"
          >
            <option value="IPC">IPC</option>
            <option value="CRPC">CrPC</option>
            <option value="IEA">Evidence Act</option>
          </select>
        </div>
        <div className="flex w-24 flex-col gap-1.5">
          <Label htmlFor="old-num">Section</Label>
          <Input id="old-num" value={num} onChange={(e) => setNum(e.target.value)} />
        </div>
        <Button type="submit" variant="secondary">
          Look up
        </Button>
      </form>
      {asked &&
        (map.isPending ? (
          <Loading label="Looking up" rows={1} />
        ) : map.isError ? (
          <ProblemState error={map.error} what="the mapping" onRetry={() => void map.refetch()} />
        ) : map.data.targets.length === 0 ? (
          <p className="text-body-s text-text-secondary">
            No correspondence for {asked.replace('-', ' §')} in the loaded table.
          </p>
        ) : (
          <ul className="flex flex-col gap-1 text-body-s">
            {map.data.targets.map((t) => (
              <li key={t.citation}>
                <button
                  type="button"
                  className="font-mono text-brand-brass hover:underline disabled:text-text-secondary disabled:no-underline"
                  disabled={!t.title}
                  onClick={() => onOpen({ act: t.act, section: t.section })}
                >
                  {t.citation}
                </button>{' '}
                {t.title ?? '— text not loaded'}
                {t.note ? ` · ${t.note}` : ''}
              </li>
            ))}
            {map.data.source && (
              <li className="text-caption text-text-secondary">
                From {map.data.source.sourceKey} ({map.data.source.versionNote})
              </li>
            )}
          </ul>
        ))}
    </section>
  );
}

function Sources() {
  const s = useListLegalSources();
  if (!s.data || s.data.items.length === 0) return null;
  return (
    <section className="rounded-card border border-line-subtle p-4 text-caption text-text-secondary">
      <h2 className="mb-2 text-body-s font-semibold text-text-primary">Loaded sources</h2>
      <ul className="flex flex-col gap-1">
        {s.data.items.map((x) => (
          <li key={x.key}>
            {x.act} · {x.title} · {x.sectionCount || '—'} sections · {x.versionNote}
          </li>
        ))}
      </ul>
    </section>
  );
}
