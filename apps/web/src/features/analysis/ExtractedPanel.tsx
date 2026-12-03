import {
  getGetEvidenceAnalysisQueryKey,
  useGetEvidenceAnalysis,
  useRunEvidenceAnalysis,
  type AnalysisRun,
  type Derivative,
  type ExtractedContent,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { Link } from '@tanstack/react-router';
import { useState } from 'react';
import { EmptyState } from '@/components/ds/EmptyState';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { LedgerStatus } from '@/components/ds/LedgerStatus';
import { TruthTag } from '@/components/ds/TruthTag';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { formatBytes, formatInstant } from '@/lib/format';

const KIND_LABEL: Record<ExtractedContent['kind'], string> = {
  OCR_TEXT: 'Text in the image (OCR)',
  TRANSCRIPT: 'Transcript',
  OBJECTS: 'Objects',
  PLATES: 'Number plates',
  KEYFRAMES: 'Keyframes',
  EXIF: 'Embedded metadata',
  DOC_META: 'Document metadata',
  DOC_TEXT: 'Document text',
  ENTITIES: 'Entities',
  PHASH: 'Perceptual hashes',
  ELA: 'Error level analysis',
  MEDIA_INFO: 'Media info',
};

const JOB_LABEL: Record<string, string> = {
  QUEUED: 'Queued',
  RUNNING: 'Running',
  SUCCEEDED: 'Done',
  FAILED: 'Failed',
  SKIPPED_UNSUPPORTED: 'Format not supported yet',
};

type Json = Record<string, unknown>;

function parse(x: ExtractedContent): Json | null {
  if (!x.contentJson) return null;
  try {
    const v: unknown = JSON.parse(x.contentJson);
    return v && typeof v === 'object' ? (v as Json) : null;
  } catch {
    return null;
  }
}

const list = (v: unknown): Json[] => (Array.isArray(v) ? (v as Json[]) : []);
const str = (v: unknown): string =>
  typeof v === 'string' ? v : typeof v === 'number' || typeof v === 'boolean' ? String(v) : '';
const pct = (v: number | null | undefined) => (v == null ? null : `${Math.round(v * 100)}%`);

/**
 * Extracted tab (P2.3, spec §13.3): machine-extracted content with the provenance of every step. Everything here
 * is a suggestion to check against the original, which is never modified (its fingerprint is shown unchanged).
 */
export function ExtractedPanel({ evidenceId, sha256 }: { evidenceId: string; sha256: string }) {
  const queryClient = useQueryClient();
  const analysis = useGetEvidenceAnalysis(evidenceId, {
    query: {
      retry: false,
      refetchInterval: (q) =>
        q.state.data?.jobs.some((j) => j.status === 'QUEUED' || j.status === 'RUNNING')
          ? 3000
          : false,
    },
  });
  const run = useRunEvidenceAnalysis();
  const [error, setError] = useState<string | null>(null);

  const start = async () => {
    setError(null);
    try {
      await run.mutateAsync({ id: evidenceId });
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      await queryClient.invalidateQueries({ queryKey: getGetEvidenceAnalysisQueryKey(evidenceId) });
    }
  };

  if (analysis.isPending) return <Loading label="Loading extracted content" rows={3} />;
  if (analysis.isError)
    return (
      <ProblemState
        error={analysis.error}
        what="extracted content"
        onRetry={() => void analysis.refetch()}
      />
    );

  const a = analysis.data;
  const job = a.jobs[0];
  const active = job && (job.status === 'QUEUED' || job.status === 'RUNNING');
  const runAgain = (
    <Button
      variant="secondary"
      size="sm"
      disabled={run.isPending || !!active}
      onClick={() => void start()}
    >
      {job ? 'Analyse again' : 'Analyse now'}
    </Button>
  );

  return (
    <div className="flex flex-col gap-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-col gap-1">
          <p className="text-body-s text-text-secondary">
            Machine-extracted suggestions — check each against the original.
          </p>
          <span className="flex items-center gap-2 text-caption text-text-secondary">
            Original unchanged
            <HashGlyph sha256={a.originalSha256} size="sm" />
            {a.originalSha256 !== sha256 && (
              <span role="alert" className="text-state-mismatch">
                fingerprint differs from the record
              </span>
            )}
          </span>
        </div>
        <div className="flex items-center gap-3">
          {job && (
            <span aria-live="polite" className="text-body-s text-text-secondary">
              {JOB_LABEL[job.status] ?? job.status}
              {job.finishedAt ? ` · ${formatInstant(job.finishedAt)}` : ''}
            </span>
          )}
          {runAgain}
        </div>
      </div>
      {error && (
        <p role="alert" className="text-body-s text-state-mismatch">
          {error}
        </p>
      )}
      {job?.error && (
        <p className="text-body-s text-text-secondary">Some steps did not complete: {job.error}</p>
      )}

      {!job ? (
        <EmptyState
          title="Not analysed yet"
          body="Analysis reads text, speech, objects and number plates and records how each result was made."
        />
      ) : a.extracted.length === 0 ? (
        <EmptyState
          title={active ? 'Analysis in progress' : 'Nothing extracted'}
          body={
            active
              ? 'Results appear here as each step finishes.'
              : 'No text, speech or objects were found, or this format has no pipeline yet.'
          }
        />
      ) : (
        <div className="flex flex-col gap-4">
          {a.extracted.map((x) => (
            <ExtractedItem key={x.id} x={x} run={a.runs.find((r) => r.id === x.runId)} />
          ))}
        </div>
      )}

      {a.derivatives.length > 0 && <Derivatives items={a.derivatives} />}
      {a.runs.length > 0 && <Provenance runs={a.runs} />}
    </div>
  );
}

function ExtractedItem({ x, run }: { x: ExtractedContent; run?: AnalysisRun }) {
  const c = parse(x);
  return (
    <section
      aria-label={KIND_LABEL[x.kind]}
      className="flex flex-col gap-2 rounded-card border border-line-subtle p-3"
    >
      <div className="flex flex-wrap items-center gap-2">
        <h3 className="text-body font-semibold">{KIND_LABEL[x.kind]}</h3>
        <TruthTag level="suggested" />
        {x.language && <span className="text-caption text-text-secondary">{x.language}</span>}
        {pct(x.confidence) && (
          <span className="text-caption text-text-secondary">confidence {pct(x.confidence)}</span>
        )}
        {run && (
          <span className="text-caption text-text-secondary">
            {run.tool} {run.toolVersion}
            {run.modelName ? ` · ${run.modelName}` : ''}
          </span>
        )}
      </div>
      <Body x={x} c={c} />
      {run?.limitations && <p className="text-caption text-text-secondary">{run.limitations}</p>}
    </section>
  );
}

function Body({ x, c }: { x: ExtractedContent; c: Json | null }) {
  switch (x.kind) {
    case 'OCR_TEXT':
    case 'DOC_TEXT':
      return <pre className="max-h-64 overflow-auto whitespace-pre-wrap text-body-s">{x.text}</pre>;
    case 'TRANSCRIPT': {
      const segs = list(c?.segments);
      return segs.length ? (
        <ol className="flex max-h-72 flex-col gap-1 overflow-auto text-body-s">
          {segs.map((s, i) => (
            <li key={i}>
              <span className="font-mono text-caption text-text-secondary">
                {Number(s.start).toFixed(1)}s
              </span>{' '}
              {str(s.text)}
            </li>
          ))}
        </ol>
      ) : (
        <p className="text-body-s">{x.text}</p>
      );
    }
    case 'OBJECTS': {
      const counts = Object.entries((c?.counts as Record<string, number> | undefined) ?? {});
      return counts.length ? (
        <ul className="flex flex-wrap gap-2">
          {counts.map(([k, n]) => (
            <li key={k} className="rounded-input bg-bg-overlay px-2 py-0.5 text-body-s">
              {k} × {n}
            </li>
          ))}
        </ul>
      ) : (
        <p className="text-body-s text-text-secondary">No objects detected.</p>
      );
    }
    case 'PLATES': {
      const plates = list(c?.plates);
      return plates.length ? (
        <ul className="flex flex-col gap-1 text-body-s">
          {plates.map((p, i) => (
            <li key={i}>
              <span className="font-mono font-semibold">{str(p.plate)}</span>
              {p.corrected === true && (
                <span className="text-caption text-text-secondary">
                  {' '}
                  · read as “{str(p.raw)}”, corrected
                </span>
              )}
              {p.t != null && (
                <span className="text-caption text-text-secondary"> · {str(p.t)}s</span>
              )}
            </li>
          ))}
        </ul>
      ) : (
        <p className="text-body-s text-text-secondary">No plate could be read.</p>
      );
    }
    case 'ENTITIES': {
      const ents = list(c?.entities);
      return ents.length ? (
        <ul className="flex flex-col gap-1 text-body-s">
          {ents.map((e, i) => (
            <li key={i}>
              <span className="text-caption text-text-secondary">{str(e.type)}</span>{' '}
              <span className="font-mono">{str(e.normalized)}</span>{' '}
              <span className="text-caption text-text-secondary">
                ({str(e.confidence).toLowerCase()}, {str(e.source)})
              </span>
            </li>
          ))}
        </ul>
      ) : (
        <p className="text-body-s text-text-secondary">
          No phone numbers, plates, IDs or addresses found.
        </p>
      );
    }
    case 'EXIF':
    case 'DOC_META':
    case 'MEDIA_INFO': {
      const summary = (x.kind === 'EXIF' ? c?.summary : x.kind === 'DOC_META' ? c?.info : c) as
        Json | undefined;
      const entries = Object.entries(summary ?? {}).filter(
        ([, v]) => v !== null && typeof v !== 'object',
      );
      return entries.length ? (
        <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-body-s">
          {entries.map(([k, v]) => (
            <div key={k} className="contents">
              <dt className="text-text-secondary">{k}</dt>
              <dd className="font-mono break-all">{str(v)}</dd>
            </div>
          ))}
        </dl>
      ) : (
        <p className="text-body-s text-text-secondary">No embedded metadata.</p>
      );
    }
    case 'PHASH':
      return (
        <p className="font-mono text-body-s">
          pHash {str(c?.phash)} · dHash {str(c?.dhash)} · aHash {str(c?.ahash)}
        </p>
      );
    case 'ELA':
      return (
        <p className="text-body-s">
          Screening signal only — not proof of editing. Max difference {str(c?.maxDiff)}, mean{' '}
          {str(c?.meanDiff)} at JPEG quality {str(c?.quality)}.
          {x.derivativeId && (
            <>
              {' '}
              <DerivativeLink id={x.derivativeId} code={x.derivativeCode} label="Open heatmap" />
            </>
          )}
        </p>
      );
    case 'KEYFRAMES':
      return (
        <p className="text-body-s text-text-secondary">
          {list(c?.keyframes).length} keyframes, listed with the derived files below.
        </p>
      );
  }
}

function DerivativeLink({ id, code, label }: { id: string; code: string | null; label: string }) {
  return (
    <Link to="/evidence/$evidenceId" params={{ evidenceId: id }} className="underline">
      {label}
      {code ? ` (${code})` : ''}
    </Link>
  );
}

function Derivatives({ items }: { items: Derivative[] }) {
  return (
    <section aria-label="Derived files" className="flex flex-col gap-2">
      <h3 className="text-body font-semibold">Derived files</h3>
      <p className="text-caption text-text-secondary">
        Each is stored encrypted and registered on the ledger as a derivative of this item.
      </p>
      <ul className="flex flex-col gap-2">
        {items.map((d) => (
          <li key={d.id} className="flex flex-wrap items-center gap-3 text-body-s">
            <DerivativeLink id={d.id} code={null} label={d.code} />
            <span className="text-text-secondary">
              {d.label ?? d.name} · {formatBytes(d.sizeBytes)}
            </span>
            <HashGlyph sha256={d.sha256} size="sm" />
            <LedgerStatus onLedger={d.onLedger} />
          </li>
        ))}
      </ul>
    </section>
  );
}

function Provenance({ runs }: { runs: AnalysisRun[] }) {
  return (
    <details className="rounded-card border border-line-subtle p-3">
      <summary className="cursor-pointer text-body font-semibold">
        Provenance ({runs.length} steps)
      </summary>
      <ul className="mt-3 flex flex-col gap-3">
        {runs.map((r) => (
          <li key={r.id} className="flex flex-col gap-1 text-caption">
            <span className="text-body-s font-semibold">
              {r.pipeline} · {r.status.toLowerCase()}
            </span>
            <span>
              {r.tool} {r.toolVersion}
              {r.modelName ? ` · model ${r.modelName} @ ${r.modelVersion ?? '?'}` : ''} · {r.host} ·{' '}
              {formatInstant(r.startedAt)}
            </span>
            {r.modelWeightsSha256 && (
              <span className="font-mono break-all">weights {r.modelWeightsSha256}</span>
            )}
            <span className="font-mono break-all">config {r.configSha256}</span>
            <span className="font-mono break-all">input {r.inputSha256.join(', ')}</span>
            {r.outputSha256.length > 0 && (
              <span className="font-mono break-all">outputs {r.outputSha256.join(', ')}</span>
            )}
            {r.warnings.length > 0 && <span>Warnings: {r.warnings.join('; ')}</span>}
          </li>
        ))}
      </ul>
    </details>
  );
}
