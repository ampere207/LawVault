// Evidence knowledge graph (P2.5, spec §13.5): case subgraph with provenance on every edge, and event chains.
import { z } from 'zod';
import { IdParams } from './common';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const GraphNodeSchema = z
  .object({
    id: z.string(),
    type: z.enum(['EVIDENCE', 'DEVICE', 'PERSON', 'LOCATION', 'ENTITY', 'EVENT', 'OTHER']),
    label: z.string(),
    props: z.record(z.string(), z.unknown()),
  })
  .meta({ id: 'GraphNode' });

export const GraphProvenanceSchema = z
  .enum(['OBSERVED', 'ALGORITHMIC', 'HUMAN_CONFIRMED'])
  .describe(
    'OBSERVED: a recorded fact (same hash, capture metadata). ALGORITHMIC: computed — a suggestion to check. ' +
      'HUMAN_CONFIRMED: reviewed and confirmed by an investigator.',
  )
  .meta({ id: 'GraphProvenance' });

export const GraphEdgeSchema = z
  .object({
    id: z.string(),
    type: z
      .string()
      .describe(
        'IN_CASE, CAPTURED_BY, COLLECTED_BY, AT, MENTIONS, DERIVED_FROM, SAME_HASH, ' +
          'NEAR_DUPLICATE, TEMPORAL_NEAR, CORRELATED, PART_OF',
      ),
    source: z.string(),
    target: z.string(),
    provenance: GraphProvenanceSchema,
    props: z
      .record(z.string(), z.unknown())
      .describe(
        'Where the edge comes from: source field, analysisRunId, suggestionId, model version, reviewer.',
      ),
  })
  .meta({ id: 'GraphEdge' });

export const ChainStepSchema = z
  .object({
    evidenceId: z.string(),
    code: z.string(),
    time: z.string().nullable(),
    flags: z
      .array(z.string())
      .describe('Gaps and conflicts, e.g. "impossible travel: 12.0 km in 3 min".'),
    via: z
      .object({
        suggestionId: z.string().nullable(),
        relation: z.string(),
        status: z.string(),
        confidence: z.number(),
        reasons: z.array(z.string()),
      })
      .nullable()
      .describe('The link that ties this step to an earlier one.'),
  })
  .meta({ id: 'ChainStep' });

export const EventChainSchema = z
  .object({
    id: z.string(),
    community: z.number().int(),
    label: z.string(),
    start: z.string().nullable(),
    end: z.string().nullable(),
    confidence: z.number(),
    untimed: z.array(z.string()),
    steps: z.array(ChainStepSchema),
  })
  .describe('Candidate event chain: a suggested reconstruction, not a finding.')
  .meta({ id: 'EventChain' });

export const CaseGraphSchema = z
  .object({
    caseId: z.string(),
    nodes: z.array(GraphNodeSchema),
    edges: z.array(GraphEdgeSchema),
    chains: z.array(EventChainSchema),
  })
  .meta({ id: 'CaseGraph' });

export const graphRoutes = {
  get: route({
    operationId: 'getCaseGraph',
    method: 'get',
    path: '/cases/{id}/graph',
    summary: 'Evidence graph of a case (every edge with provenance) and candidate event chains.',
    tags: ['graph'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: CaseGraphSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'GRAPH_UNAVAILABLE'],
  }),
};
