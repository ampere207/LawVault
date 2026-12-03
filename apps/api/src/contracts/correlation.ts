// Learned correlation (P2.4, spec §13.4): suggestions, review queue and active-learning labels.
import { z } from 'zod';
import { IdParams } from './common';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const CorrelationRelationSchema = z
  .enum(['DUPLICATE', 'RELATED', 'SUPPLEMENTARY', 'UNRELATED'])
  .meta({ id: 'CorrelationRelation' });

export const SuggestionStatusSchema = z
  .enum(['SUGGESTED', 'CONFIRMED', 'REJECTED', 'INCONCLUSIVE'])
  .meta({ id: 'SuggestionStatus' });

export const CorrelationReasonSchema = z
  .object({
    feature: z.string(),
    text: z
      .string()
      .describe('Plain wording, e.g. "Δt = 4 min" or "No GPS on one item (missing)".'),
    weight: z
      .number()
      .describe('Signed TreeSHAP contribution toward the suggested relation (log-odds).'),
    label: z.string().describe('text + weight, e.g. "Δt = 4 min (+0.21 toward Supplementary)".'),
  })
  .meta({ id: 'CorrelationReason' });

export const CorrelationItemSchema = z
  .object({
    id: z.uuid(),
    code: z.string(),
    title: z.string(),
    mediaType: z.string(),
    capturedAt: z.iso.datetime().nullable(),
    lat: z.number().nullable(),
    lon: z.number().nullable(),
    deviceId: z.string().nullable(),
    collector: z.string().nullable(),
    sha256: z.string(),
  })
  .meta({ id: 'CorrelationItem' });

export const CorrelationSuggestionSchema = z
  .object({
    id: z.uuid(),
    caseId: z.uuid(),
    a: CorrelationItemSchema,
    b: CorrelationItemSchema,
    relation: CorrelationRelationSchema.describe(
      'Suggested relation — a suggestion to review, never proof.',
    ),
    confidence: z.number(),
    probs: z.record(z.string(), z.number()),
    uncertainty: z.number(),
    reasons: z.array(CorrelationReasonSchema),
    engine: z.string(),
    modelVersion: z.string(),
    status: SuggestionStatusSchema,
    reviewLabel: CorrelationRelationSchema.nullable(),
    reviewNote: z.string().nullable(),
    reviewedBy: z.string().nullable(),
    reviewedAt: z.iso.datetime().nullable(),
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'CorrelationSuggestion' });

export const CorrelationQueueSchema = z
  .enum(['suggested', 'uncertain', 'reviewed'])
  .describe(
    'suggested: open links the model proposes (not Unrelated), most confident first; uncertain: "Help the model" — ' +
      'open pairs the model is least sure about (uncertainty sampling); reviewed: decided pairs.',
  )
  .meta({ id: 'CorrelationQueue' });

export const CorrelationListQuery = z.object({
  queue: CorrelationQueueSchema.optional().describe('Default: suggested.'),
  limit: z.coerce.number().int().min(1).max(200).default(50),
});

export const CorrelationListSchema = z
  .object({
    items: z.array(CorrelationSuggestionSchema),
    modelVersion: z.string().nullable(),
    counts: z.object({
      suggested: z.number().int(),
      uncertain: z.number().int(),
      reviewed: z.number().int(),
    }),
  })
  .meta({ id: 'CorrelationList' });

export const CorrelationReviewBody = z
  .object({
    decision: z.enum(['CONFIRM', 'REJECT', 'INCONCLUSIVE']),
    correctedRelation: CorrelationRelationSchema.optional().describe(
      'On REJECT: the relation the reviewer believes instead (default UNRELATED).',
    ),
    note: z.string().max(1000).optional(),
  })
  .meta({ id: 'CorrelationReview' });

export const CorrelationRescoreSchema = z
  .object({ queued: z.boolean() })
  .meta({ id: 'CorrelationRescore' });

export const correlationRoutes = {
  list: route({
    operationId: 'listCaseCorrelations',
    method: 'get',
    path: '/cases/{id}/correlations',
    summary:
      'Correlation suggestions for a case: suggested links, the "Help the model" queue, or reviewed pairs.',
    tags: ['correlation'],
    auth: true,
    params: IdParams,
    query: CorrelationListQuery,
    response: { status: 200, schema: CorrelationListSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  review: route({
    operationId: 'reviewCorrelation',
    method: 'post',
    path: '/correlations/{id}/review',
    summary: 'Confirm, reject or mark inconclusive; the decision becomes an investigator label.',
    tags: ['correlation'],
    auth: true,
    params: IdParams,
    body: CorrelationReviewBody,
    response: { status: 200, schema: CorrelationSuggestionSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED'],
  }),
  rescore: route({
    operationId: 'rescoreCaseCorrelations',
    method: 'post',
    path: '/cases/{id}/correlations/run',
    summary:
      'Ask the AI worker to score every evidence pair in the case again with the current model.',
    tags: ['correlation'],
    auth: true,
    params: IdParams,
    response: { status: 202, schema: CorrelationRescoreSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'ANALYSIS_UNAVAILABLE'],
  }),
};

// ---- internal (AI worker ↔ API) ----------------------------------------------------------------------------------

export const InternalSuggestionsBody = z.object({
  engine: z.string().min(1).max(80),
  modelVersion: z.string().min(1).max(80),
  suggestions: z
    .array(
      z.object({
        aId: z.uuid(),
        bId: z.uuid(),
        relation: CorrelationRelationSchema,
        confidence: z.number().min(0).max(1),
        probs: z.record(z.string(), z.number()),
        uncertainty: z.number().min(0).max(1),
        reasons: z.array(CorrelationReasonSchema).max(10),
        features: z.record(z.string(), z.number().nullable()),
      }),
    )
    .max(20000),
});
