// Tamper screening (P2.6, spec §13.6): anomalies flagged for review, and the review workflow.
import { z } from 'zod';
import { IdParams } from './common';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const AnomalyKindSchema = z
  .enum([
    'ELA_SUSPECT',
    'METADATA_INCONSISTENT',
    'DEEPFAKE_SUSPECT',
    'FORMAT_CHANGE',
    'LOCATION_TIME_CONFLICT',
    'INSIDER_ACCESS',
  ])
  .meta({ id: 'AnomalyKind' });

export const AnomalyStatusSchema = z
  .enum(['OPEN', 'DISMISSED', 'ESCALATED', 'CONFIRMED'])
  .meta({ id: 'AnomalyStatus' });

export const AnomalySchema = z
  .object({
    id: z.uuid(),
    caseId: z.uuid().nullable(),
    evidence: z
      .object({ id: z.uuid(), code: z.string(), title: z.string(), mediaType: z.string() })
      .nullable(),
    kind: AnomalyKindSchema,
    rule: z.string(),
    score: z.number().describe('Strength of the signal in [0, 1]; not a probability of tampering.'),
    summary: z.string().describe('Plain wording of what was flagged for review.'),
    details: z.record(z.string(), z.unknown()),
    limitations: z.string(),
    engine: z.string(),
    modelVersion: z.string(),
    jobId: z.uuid().nullable(),
    status: AnomalyStatusSchema,
    reviewNote: z.string().nullable(),
    reviewedBy: z.string().nullable(),
    reviewedAt: z.iso.datetime().nullable(),
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'Anomaly' });

export const AnomalyListQuery = z.object({
  status: z
    .enum(['open', 'reviewed', 'all'])
    .optional()
    .describe('open (default): OPEN and ESCALATED; reviewed: DISMISSED and CONFIRMED.'),
  evidenceId: z.uuid().optional().describe('Only flags on this evidence item.'),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

export const AnomalyListSchema = z
  .object({
    items: z.array(AnomalySchema),
    counts: z.object({ open: z.number().int(), reviewed: z.number().int() }),
  })
  .meta({ id: 'AnomalyList' });

export const AnomalyReviewBody = z
  .object({
    decision: z
      .enum(['DISMISS', 'ESCALATE', 'CONFIRM'])
      .describe(
        'DISMISS: explained / not a concern; ESCALATE: needs an expert examination; CONFIRM: the reviewer ' +
          'confirms the inconsistency is real (not that the evidence is fake).',
      ),
    note: z.string().trim().min(3).max(1000).describe('Why — kept with the decision.'),
  })
  .meta({ id: 'AnomalyReview' });

export const anomalyRoutes = {
  list: route({
    operationId: 'listCaseAnomalies',
    method: 'get',
    path: '/cases/{id}/anomalies',
    summary:
      'Screening flags for a case (flagged for review, with the model and version that raised them).',
    tags: ['anomalies'],
    auth: true,
    params: IdParams,
    query: AnomalyListQuery,
    response: { status: 200, schema: AnomalyListSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  review: route({
    operationId: 'reviewAnomaly',
    method: 'post',
    path: '/anomalies/{id}/review',
    summary: 'Dismiss, escalate or confirm a screening flag, with a note.',
    tags: ['anomalies'],
    auth: true,
    params: IdParams,
    body: AnomalyReviewBody,
    response: { status: 200, schema: AnomalySchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'CONFLICT'],
  }),
};

// ---- internal (AI worker ↔ API) ----------------------------------------------------------------------------------

export const InternalAnomaliesBody = z.object({
  engine: z.string().min(1).max(80),
  findings: z
    .array(
      z.object({
        kind: AnomalyKindSchema.exclude(['INSIDER_ACCESS']),
        rule: z.string().min(1).max(80),
        score: z.number().min(0).max(1),
        summary: z.string().min(1).max(300),
        details: z.record(z.string(), z.unknown()),
        limitations: z.string().min(1).max(1000),
        modelVersion: z.string().min(1).max(80),
      }),
    )
    .max(50),
});
