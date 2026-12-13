import {
  useGetCaseGraph,
  type CaseGraph,
  type EventChain,
  type GraphEdge,
  type GraphNode,
} from '@lawvault/api-client-ts';
import { Link } from '@tanstack/react-router';
import type { Core, ElementDefinition } from 'cytoscape';
import { useEffect, useId, useMemo, useRef, useState } from 'react';
import { useUi } from '@/app/ui-store';
import { EmptyState } from '@/components/ds/EmptyState';
import { TruthTag } from '@/components/ds/TruthTag';
import { Loading, ProblemState } from '@/features/cases/states';
import { formatInstant } from '@/lib/format';

type Selected = { kind: 'node'; node: GraphNode } | { kind: 'edge'; edge: GraphEdge } | null;

const NODE_LABEL: Record<GraphNode['type'], string> = {
  EVIDENCE: 'Evidence',
  DEVICE: 'Device',
  PERSON: 'Person',
  LOCATION: 'Place',
  ENTITY: 'Entity',
  EVENT: 'Event',
  OTHER: 'Other',
};

const EDGE_LABEL: Record<string, string> = {
  CAPTURED_BY: 'captured by',
  COLLECTED_BY: 'collected by',
  AT: 'at',
  MENTIONS: 'mentions',
  DERIVED_FROM: 'derived from',
  SAME_HASH: 'same file hash',
  NEAR_DUPLICATE: 'near-duplicate image',
  TEMPORAL_NEAR: 'close in time',
  CORRELATED: 'correlated',
  PART_OF: 'part of event',
};

const PROVENANCE: Record<
  GraphEdge['provenance'],
  { level: 'observed' | 'suggested' | 'confirmed'; text: string }
> = {
  OBSERVED: { level: 'observed', text: 'Observed — a recorded fact' },
  ALGORITHMIC: { level: 'suggested', text: 'Suggested — computed, check before relying on it' },
  HUMAN_CONFIRMED: { level: 'confirmed', text: 'Confirmed by an investigator' },
};

/** Reads design-token colours once (Cytoscape needs concrete values). */
function tokens() {
  const css = getComputedStyle(document.documentElement);
  const v = (n: string, fallback: string) =>
    css.getPropertyValue(`--lv-color-${n}`).trim() || fallback;
  return {
    text: v('text-primary', '#e8e6e1'),
    muted: v('text-secondary', '#a8a49b'),
    line: v('line-strong', '#555'),
    raised: v('bg-raised', '#222'),
    sunken: v('bg-sunken', '#111'),
    brass: v('brand-brass', '#b8954a'),
    observed: v('truth-observed', '#7a8fa6'),
    suggested: v('truth-suggested', '#c9a54a'),
    confirmed: v('truth-confirmed', '#5fa77a'),
    mismatch: v('state-mismatch', '#c0504d'),
  };
}

function elements(
  g: CaseGraph,
  show: { context: boolean; rejected: boolean },
): ElementDefinition[] {
  const keepNode = (n: GraphNode) => n.type === 'EVIDENCE' || n.type === 'EVENT' || show.context;
  const nodes = g.nodes.filter(keepNode);
  const ids = new Set(nodes.map((n) => n.id));
  const edges = g.edges.filter(
    (e) =>
      ids.has(e.source) &&
      ids.has(e.target) &&
      (show.rejected || !(e.type === 'CORRELATED' && e.props['status'] === 'REJECTED')),
  );
  return [
    ...nodes.map((n) => ({
      data: {
        id: n.id,
        label: n.label,
        type: n.type,
        derived: n.props['kind'] === 'DERIVATIVE' ? 1 : 0,
      },
    })),
    ...edges.map((e) => ({
      data: {
        id: e.id,
        source: e.source,
        target: e.target,
        type: e.type,
        provenance: e.provenance,
        rejected: e.props['status'] === 'REJECTED' ? 1 : 0,
        label: e.type === 'CORRELATED' ? String(e.props['class'] ?? '').toLowerCase() : '',
      },
    })),
  ];
}

/** Evidence graph (spec §13.5): truth-styled edges, every edge explained with its provenance. */
export function GraphPanel({ caseId }: { caseId: string }) {
  const graph = useGetCaseGraph(caseId);
  const [show, setShow] = useState({ context: true, rejected: false });
  const [selected, setSelected] = useState<Selected>(null);

  if (graph.isPending) return <Loading label="Loading graph" rows={4} />;
  if (graph.isError)
    return (
      <ProblemState
        error={graph.error}
        what="this case’s graph"
        onRetry={() => void graph.refetch()}
      />
    );
  const g = graph.data;
  if (g.nodes.length === 0)
    return (
      <EmptyState
        title="No graph yet"
        body="The graph is built after evidence is analysed and scored. Add evidence, or re-score the case from the Correlations tab."
      />
    );

  return (
    <div className="flex flex-col gap-4">
      <div className="flex flex-wrap items-center gap-4 text-body-s">
        <Toggle
          label="People, devices, places and entities"
          checked={show.context}
          onChange={(context) => setShow({ ...show, context })}
        />
        <Toggle
          label="Rejected links"
          checked={show.rejected}
          onChange={(rejected) => setShow({ ...show, rejected })}
        />
        <span className="flex items-center gap-2 text-text-secondary">
          <TruthTag level="observed" /> solid
          <TruthTag level="suggested" /> dashed
          <TruthTag level="confirmed" /> double
        </span>
      </div>
      <div className="grid gap-4 lg:grid-cols-[1fr_22rem]">
        <Canvas graph={g} show={show} onSelect={setSelected} />
        <Details selected={selected} graph={g} />
      </div>
      <Chains chains={g.chains} />
    </div>
  );
}

function Toggle({
  label,
  checked,
  onChange,
}: {
  label: string;
  checked: boolean;
  onChange: (v: boolean) => void;
}) {
  const id = useId();
  return (
    <span className="inline-flex items-center gap-2">
      <input
        id={id}
        type="checkbox"
        checked={checked}
        onChange={(e) => onChange(e.target.checked)}
      />
      <label htmlFor={id}>{label}</label>
    </span>
  );
}

function Canvas({
  graph,
  show,
  onSelect,
}: {
  graph: CaseGraph;
  show: { context: boolean; rejected: boolean };
  onSelect: (s: Selected) => void;
}) {
  const ref = useRef<HTMLDivElement>(null);
  const els = useMemo(() => elements(graph, show), [graph, show]);
  const [failed, setFailed] = useState(false);
  // Cytoscape takes concrete colours, so the canvas is redrawn when the theme changes.
  const theme = useUi((s) => s.theme);

  useEffect(() => {
    let cy: Core | undefined;
    let cancelled = false;
    // Loaded on demand: keeps the graph library out of the main bundle and out of non-graph screens.
    void import('cytoscape')
      .then(({ default: cytoscape }) => {
        if (cancelled || !ref.current) return;
        const t = tokens();
        cy = cytoscape({
          container: ref.current,
          elements: els,
          layout: { name: 'cose', animate: false, randomize: false, nodeRepulsion: () => 9000 },
          style: [
            {
              selector: 'node',
              style: {
                label: 'data(label)',
                color: t.text,
                'font-size': 10,
                'text-valign': 'bottom',
                'text-margin-y': 4,
                'background-color': t.raised,
                'border-width': 1,
                'border-color': t.line,
                width: 18,
                height: 18,
              },
            },
            {
              selector: 'node[type = "EVIDENCE"]',
              style: { shape: 'round-rectangle', 'border-color': t.brass, width: 26, height: 20 },
            },
            {
              selector: 'node[derived = 1]',
              style: { 'border-style': 'dashed', width: 18, height: 14 },
            },
            {
              selector: 'node[type = "EVENT"]',
              style: { shape: 'diamond', 'border-color': t.suggested },
            },
            { selector: 'node[type = "ENTITY"]', style: { shape: 'tag' } },
            { selector: 'node[type = "LOCATION"]', style: { shape: 'triangle' } },
            {
              selector: 'edge',
              style: {
                width: 1.5,
                'curve-style': 'bezier',
                'line-color': t.observed,
                'target-arrow-shape': 'none',
                label: 'data(label)',
                'font-size': 9,
                color: t.muted,
              },
            },
            {
              selector: 'edge[provenance = "ALGORITHMIC"]',
              style: { 'line-style': 'dashed', 'line-color': t.suggested },
            },
            {
              // Cytoscape has no double line style: a thin canvas-coloured core outlined on both sides
              // in the confirmed colour draws one (spec §19.4: confirmed = double).
              selector: 'edge[provenance = "HUMAN_CONFIRMED"]',
              style: {
                width: 3,
                'line-color': t.sunken,
                'line-outline-width': 1.5,
                'line-outline-color': t.confirmed,
              },
            },
            { selector: 'edge[rejected = 1]', style: { 'line-color': t.mismatch, opacity: 0.5 } },
            { selector: ':selected', style: { 'overlay-color': t.brass, 'overlay-opacity': 0.25 } },
          ],
        });
        cy.on('tap', 'node', (e) => {
          const n = graph.nodes.find((x) => x.id === e.target.id());
          if (n) onSelect({ kind: 'node', node: n });
        });
        cy.on('tap', 'edge', (e) => {
          const ed = graph.edges.find((x) => x.id === e.target.id());
          if (ed) onSelect({ kind: 'edge', edge: ed });
        });
      })
      .catch(() => setFailed(true));
    return () => {
      cancelled = true;
      cy?.destroy();
    };
  }, [els, graph, onSelect, theme]);

  if (failed)
    return (
      <EmptyState
        title="Couldn’t draw the graph"
        body="The graph view failed to load. Reload the page to try again."
      />
    );
  return (
    <div
      ref={ref}
      role="img"
      aria-label={`Evidence graph: ${graph.nodes.length} nodes, ${graph.edges.length} links. Select a node or link for details; the event chains below list the same information as text.`}
      className="h-[32rem] rounded-card border border-line-subtle bg-bg-sunken"
    />
  );
}

function Details({ selected, graph }: { selected: Selected; graph: CaseGraph }) {
  if (!selected)
    return (
      <aside className="raised rounded-card border border-line-subtle p-4 text-body-s text-text-secondary">
        Select a node or a link to see where it comes from.
      </aside>
    );
  if (selected.kind === 'node') {
    const n = selected.node;
    return (
      <aside className="raised flex flex-col gap-2 rounded-card border border-line-subtle p-4 text-body-s">
        <h2 className="text-body font-medium">
          {NODE_LABEL[n.type]}: {n.label}
        </h2>
        {n.type === 'EVIDENCE' && n.props['kind'] !== 'DERIVATIVE' && (
          <Link
            to="/evidence/$evidenceId"
            params={{ evidenceId: n.id }}
            className="text-brand-brass underline-offset-2 hover:underline"
          >
            Open evidence
          </Link>
        )}
        <Props props={n.props} />
      </aside>
    );
  }
  const e = selected.edge;
  const name = (id: string) => graph.nodes.find((x) => x.id === id)?.label ?? id;
  const p = PROVENANCE[e.provenance];
  const reasons = Array.isArray(e.props['reasons']) ? (e.props['reasons'] as string[]) : [];
  return (
    <aside className="raised flex flex-col gap-2 rounded-card border border-line-subtle p-4 text-body-s">
      <h2 className="text-body font-medium">
        {name(e.source)} — {EDGE_LABEL[e.type] ?? e.type} — {name(e.target)}
      </h2>
      <TruthTag level={p.level} label={p.text} />
      {reasons.length > 0 && (
        <ul className="flex flex-col gap-1">
          {reasons.map((r) => (
            <li key={r}>{r}</li>
          ))}
        </ul>
      )}
      <Props props={Object.fromEntries(Object.entries(e.props).filter(([k]) => k !== 'reasons'))} />
    </aside>
  );
}

const PROP_LABEL: Record<string, string> = {
  source: 'Source',
  analysisRunId: 'Analysis run',
  analysisJobId: 'Analysis job',
  suggestionId: 'Suggestion',
  modelVersion: 'Model version',
  engine: 'Engine',
  status: 'Review status',
  reviewedBy: 'Reviewed by',
  class: 'Relation',
  confidence: 'Confidence',
  hamming: 'pHash distance',
  deltaSec: 'Time apart (s)',
  accuracyM: 'Accuracy (m)',
  transform: 'Transform',
  order: 'Step',
};

function Props({ props }: { props: Record<string, unknown> }) {
  const rows = Object.entries(props).filter(
    ([k, v]) => v !== null && v !== undefined && v !== '' && !['id', 'caseId', 'key'].includes(k),
  );
  return (
    <dl className="grid grid-cols-[auto_1fr] gap-x-3 gap-y-1">
      {rows.map(([k, v]) => (
        <div key={k} className="contents">
          <dt className="text-text-secondary">{PROP_LABEL[k] ?? k}</dt>
          <dd className="break-all">
            {typeof v === 'number' ? String(Math.round(v * 1000) / 1000) : String(v)}
          </dd>
        </div>
      ))}
    </dl>
  );
}

function Chains({ chains }: { chains: EventChain[] }) {
  if (chains.length === 0)
    return (
      <EmptyState
        title="No event chains yet"
        body="Chains form when confirmed or high-confidence links connect evidence items."
      />
    );
  return (
    <section aria-label="Candidate event chains" className="flex flex-col gap-3">
      <h2 className="text-body font-medium">Candidate event chains</h2>
      <p className="text-body-s text-text-secondary">
        Suggested reconstructions from linked evidence, ordered by time claims — check each step
        before relying on it.
      </p>
      <ol className="flex flex-col gap-3">
        {chains.map((c) => (
          <li key={c.id} className="raised rounded-card border border-line-subtle p-3 text-body-s">
            <div className="flex flex-wrap items-center gap-2">
              <TruthTag level="suggested" label={`Suggested chain (${c.confidence.toFixed(2)})`} />
              <span className="text-text-secondary">
                {c.start ? formatInstant(c.start) : 'no time'}{' '}
                {c.end && c.end !== c.start ? `→ ${formatInstant(c.end)}` : ''}
              </span>
            </div>
            <ol className="mt-2 flex flex-col gap-1">
              {c.steps.map((s, i) => (
                <li key={s.evidenceId} className="flex flex-col">
                  <span>
                    {i + 1}. <strong>{s.code}</strong> {s.time ? formatInstant(s.time) : ''}
                    {s.via && (
                      <span className="text-text-secondary">
                        {' '}
                        — {s.via.relation.toLowerCase()} ({s.via.status.toLowerCase()},{' '}
                        {s.via.confidence.toFixed(2)})
                        {s.via.reasons[0] ? `: ${s.via.reasons[0]}` : ''}
                      </span>
                    )}
                  </span>
                  {s.flags.map((f) => (
                    <span key={f} className="text-state-mismatch">
                      ⚠ {f}
                    </span>
                  ))}
                </li>
              ))}
            </ol>
            {c.untimed.length > 0 && (
              <p className="mt-1 text-text-secondary">
                {c.untimed.length} linked item(s) have no time claim (gap).
              </p>
            )}
          </li>
        ))}
      </ol>
    </section>
  );
}
