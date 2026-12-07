import { useGetLegalSection, type LegalHit } from '@lawvault/api-client-ts';
import { Fragment } from 'react';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { TruthTag } from '@/components/ds/TruthTag';
import { Loading, ProblemState } from '@/features/cases/states';

/** Statute excerpt with matched words marked. Server marks them with ⟦ ⟧; rendered as text, never as HTML. */
export function Excerpt({ text }: { text: string }) {
  const parts = text.split(/(⟦[^⟧]*⟧)/g);
  return (
    <q className="text-body-s text-text-primary">
      {parts.map((p, i) =>
        p.startsWith('⟦') && p.endsWith('⟧') ? (
          <mark key={i} className="rounded-sm bg-brand-brass/25 px-0.5 text-text-primary">
            {p.slice(1, -1)}
          </mark>
        ) : (
          <Fragment key={i}>{p}</Fragment>
        ),
      )}
    </q>
  );
}

export function HitList({
  hits,
  suggested = false,
  onOpen,
}: {
  hits: LegalHit[];
  suggested?: boolean;
  onOpen: (h: LegalHit) => void;
}) {
  return (
    <ul className="divide-y divide-line-subtle">
      {hits.map((h) => (
        <li key={`${h.citation}`} className="flex flex-col gap-1.5 p-4">
          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => onOpen(h)}
              className="font-mono font-semibold text-brand-brass hover:underline"
            >
              {h.citation}
            </button>
            <span className="font-semibold">{h.title}</span>
            {suggested && <TruthTag level="suggested" label="Suggested for review" />}
          </div>
          {h.chapter && <p className="text-caption text-text-secondary">{h.chapter}</p>}
          <Excerpt text={h.excerpt} />
          <p className="text-caption text-text-secondary">
            {h.matchedTerms.length > 0 ? `Matched: ${h.matchedTerms.join(', ')} · ` : ''}
            From {h.source.sourceKey} ({h.source.versionNote})
          </p>
        </li>
      ))}
    </ul>
  );
}

export function SectionView({ act, section }: { act: string; section: string }) {
  const s = useGetLegalSection(act, section);
  if (s.isPending) return <Loading label="Loading section" rows={4} />;
  if (s.isError)
    return <ProblemState error={s.error} what="this section" onRetry={() => void s.refetch()} />;
  const d = s.data;
  return (
    <article className="flex flex-col gap-3">
      <header>
        <p className="font-mono text-brand-brass">{d.citation}</p>
        <h3 className="font-display text-heading">{d.title}</h3>
        {d.chapter && <p className="text-caption text-text-secondary">{d.chapter}</p>}
      </header>
      <TruthTag level="observed" label="Stored official text" className="self-start" />
      {d.parts.map((p, i) => (
        <p key={i} className="text-body whitespace-pre-line">
          {p.text}
        </p>
      ))}
      {(d.mapsFrom.length > 0 || d.mapsTo.length > 0) && (
        <div className="text-body-s">
          {d.mapsFrom.length > 0 && (
            <p>
              Corresponds to (older law):{' '}
              {d.mapsFrom.map((m) => `${m.act} §${m.section}`).join(', ')}
            </p>
          )}
          {d.mapsTo.length > 0 && (
            <p>Replaced by: {d.mapsTo.map((m) => `${m.act} §${m.section}`).join(', ')}</p>
          )}
        </div>
      )}
      <footer className="flex flex-col gap-1 border-t border-line-subtle pt-3 text-caption text-text-secondary">
        <span>
          Source: {d.source.sourceKey} · {d.source.versionNote}
        </span>
        <a href={d.source.sourceUrl} target="_blank" rel="noreferrer" className="hover:underline">
          {d.source.sourceUrl}
        </a>
        <span className="inline-flex items-center gap-2">
          File SHA-256 <HashGlyph sha256={d.source.fileSha256} size="sm" />
        </span>
      </footer>
    </article>
  );
}
