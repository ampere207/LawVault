// Content intelligence (P2.3, spec §13.1–13.3): analysis jobs, provenance runs, extracted content, derivatives.
import { z } from 'zod';
import { IdParams } from './common';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];
const Sha256 = z.string().regex(/^[0-9a-f]{64}$/, 'lowercase hex SHA-256');

export const AnalysisStatusSchema = z
  .enum(['QUEUED', 'RUNNING', 'SUCCEEDED', 'FAILED', 'SKIPPED_UNSUPPORTED'])
  .describe(
    'SKIPPED_UNSUPPORTED: the format has no pipeline yet; recorded, never silently ignored.',
  )
  .meta({ id: 'AnalysisStatus' });

export const ExtractedKindSchema = z
  .enum([
    'OCR_TEXT',
    'TRANSCRIPT',
    'OBJECTS',
    'PLATES',
    'KEYFRAMES',
    'EXIF',
    'DOC_META',
    'DOC_TEXT',
    'ENTITIES',
    'PHASH',
    'ELA',
    'MEDIA_INFO',
  ])
  .meta({ id: 'ExtractedKind' });

export const AnalysisJobSchema = z
  .object({
    id: z.uuid(),
    pipeline: z.string(),
    status: AnalysisStatusSchema,
    attempts: z.number().int(),
    error: z.string().nullable(),
    createdAt: z.iso.datetime(),
    startedAt: z.iso.datetime().nullable(),
    finishedAt: z.iso.datetime().nullable(),
  })
  .meta({ id: 'AnalysisJob' });

export const AnalysisRunSchema = z
  .object({
    id: z.uuid(),
    jobId: z.uuid(),
    pipeline: z.string(),
    tool: z.string(),
    toolVersion: z.string(),
    modelName: z.string().nullable(),
    modelVersion: z.string().nullable(),
    modelWeightsSha256: z.string().nullable(),
    configJson: z.string().describe('The exact configuration the step ran with (JSON text).'),
    configSha256: Sha256,
    inputSha256: z.array(Sha256),
    outputSha256: z.array(Sha256),
    startedAt: z.iso.datetime(),
    finishedAt: z.iso.datetime(),
    host: z.string(),
    status: AnalysisStatusSchema,
    warnings: z.array(z.string()),
    limitations: z.string().nullable(),
  })
  .describe('Provenance record (spec §13.2): enough to re-run the step and get the same output.')
  .meta({ id: 'AnalysisRun' });

export const ExtractedContentSchema = z
  .object({
    id: z.uuid(),
    kind: ExtractedKindSchema,
    runId: z.uuid(),
    derivativeId: z.uuid().nullable(),
    derivativeCode: z.string().nullable(),
    language: z.string().nullable(),
    text: z.string().nullable(),
    contentJson: z.string().nullable().describe('Structured result (JSON text), e.g. detections.'),
    confidence: z.number().nullable(),
  })
  .describe('Machine-extracted: a suggestion to check, not a finding.')
  .meta({ id: 'ExtractedContent' });

export const DerivativeSchema = z
  .object({
    id: z.uuid(),
    code: z.string(),
    pipeline: z.string(),
    name: z.string(),
    label: z.string().nullable(),
    mimeType: z.string(),
    sha256: Sha256,
    sizeBytes: z.number().int(),
    onLedger: z.boolean(),
  })
  .meta({ id: 'Derivative' });

export const EvidenceAnalysisSchema = z
  .object({
    evidenceId: z.uuid(),
    originalSha256: Sha256,
    jobs: z.array(AnalysisJobSchema),
    runs: z.array(AnalysisRunSchema),
    extracted: z.array(ExtractedContentSchema),
    derivatives: z.array(DerivativeSchema),
  })
  .meta({ id: 'EvidenceAnalysis' });

export const analysisRoutes = {
  get: route({
    operationId: 'getEvidenceAnalysis',
    method: 'get',
    path: '/evidence/{id}/analysis',
    summary:
      'Content analysis of an evidence item: jobs, provenance, extracted content and derivatives.',
    tags: ['analysis'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: EvidenceAnalysisSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'APPROVAL_REQUIRED'],
  }),
  run: route({
    operationId: 'runEvidenceAnalysis',
    method: 'post',
    path: '/evidence/{id}/analysis',
    summary: 'Queue content analysis again (e.g. for evidence registered before P2.3).',
    tags: ['analysis'],
    auth: true,
    params: IdParams,
    response: { status: 202, schema: AnalysisJobSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'ANALYSIS_UNAVAILABLE', 'ANALYSIS_IN_PROGRESS'],
  }),
};

// ---- internal (AI worker ↔ API): not part of the public OpenAPI, validated with the same zod schemas ----------

export const InternalStartResponse = z.object({
  job: z.object({ id: z.uuid(), pipeline: z.string(), attempts: z.number().int() }),
  evidence: z.object({
    id: z.uuid(),
    code: z.string(),
    caseId: z.uuid(),
    sha256: Sha256,
    sizeBytes: z.number().int(),
    mimeType: z.string(),
    mediaType: z.string(),
    originalFilename: z.string(),
  }),
  /** Signed, short-lived path for the verified plaintext stream. */
  contentPath: z.string(),
});

/** Derivative bytes arrive as the raw request body (application/octet-stream); these are the query fields. */
export const InternalDerivativeQuery = z.object({
  pipeline: z.string().min(1).max(40),
  name: z.string().regex(/^[A-Za-z0-9._-]{1,120}$/),
  label: z.string().max(200).optional(),
  mimeType: z.string().min(3).max(100),
  sha256: Sha256,
});

export const InternalRunBody = z.object({
  pipeline: z.string().min(1).max(40),
  tool: z.string().min(1),
  toolVersion: z.string().min(1),
  modelName: z.string().nullable().optional(),
  modelVersion: z.string().nullable().optional(),
  modelWeightsSha256: z.string().nullable().optional(),
  config: z.record(z.string(), z.unknown()),
  configSha256: Sha256,
  inputSha256: z.array(Sha256).min(1),
  outputSha256: z.array(Sha256),
  startedAt: z.iso.datetime(),
  finishedAt: z.iso.datetime(),
  host: z.string().min(1),
  status: AnalysisStatusSchema,
  warnings: z.array(z.string()),
  limitations: z.string().nullable().optional(),
  extracted: z.array(
    z.object({
      kind: ExtractedKindSchema,
      derivativeName: z.string().optional(),
      language: z.string().nullable().optional(),
      text: z.string().nullable().optional(),
      content: z.unknown().optional(),
      confidence: z.number().nullable().optional(),
    }),
  ),
});

export const InternalFinishBody = z.object({
  status: z.enum(['SUCCEEDED', 'FAILED', 'SKIPPED_UNSUPPORTED']),
  error: z.string().max(2000).optional(),
});
