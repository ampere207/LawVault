import { z } from 'zod';
import { route } from './registry';

// Grounded copilot (spec §16). The copilot is read-only and permission-scoped: it answers from records of one case
// the caller may read, every fact carries a citation that post-verification checked, and it can only *propose*
// actions, which the client runs through the normal endpoints after a confirmation.

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const CopilotIntentSchema = z
  .enum(['BRIEFING', 'QA', 'EXPLAIN', 'PLAN', 'LEGAL', 'DRAFT', 'OUT_OF_SCOPE'])
  .meta({ id: 'CopilotIntent' });

export const CopilotTruthSchema = z
  .enum(['FACT', 'INFERENCE', 'SUGGESTION'])
  .describe(
    'FACT: states what a cited record says · INFERENCE: reasoning over cited records, marked as such · ' +
      'SUGGESTION: a proposal for the investigator (spec §19.4 truth levels).',
  )
  .meta({ id: 'CopilotTruth' });

export const CopilotCitationSchema = z
  .object({
    ref: z
      .string()
      .describe('What the answer cites, e.g. LV-EV-2026-000012, LV-TSK-1a2b3c4d, BNS §103.'),
    kind: z.enum(['CASE', 'EVIDENCE', 'TASK', 'CORRELATION', 'LEGAL']),
    targetId: z
      .string()
      .nullable()
      .describe('Id to open: evidence/task/correlation UUID; null for legal.'),
    label: z.string(),
  })
  .meta({ id: 'CopilotCitation' });

export const CopilotSegmentSchema = z
  .object({
    text: z.string(),
    truth: CopilotTruthSchema,
    citations: z.array(z.string()).describe('Refs from `citations` that support this sentence.'),
  })
  .meta({ id: 'CopilotSegment' });

export const CopilotActionSchema = z
  .discriminatedUnion('kind', [
    z.object({
      kind: z.literal('OPEN_EVIDENCE'),
      label: z.string(),
      evidenceId: z.uuid(),
      ref: z.string(),
    }),
    z.object({
      kind: z.literal('REVIEW_CORRELATION'),
      label: z.string(),
      correlationId: z.uuid(),
      ref: z.string(),
    }),
    z.object({
      kind: z.literal('CREATE_TASK'),
      label: z.string(),
      title: z.string().max(200),
      instructions: z.string().max(2000).nullable(),
      lat: z.number().nullable().describe('From the cited item, when it has a location claim.'),
      lon: z.number().nullable(),
      basedOn: z.string().nullable().describe('Ref the proposal is based on.'),
    }),
  ])
  .describe('A proposal only. The client confirms with the user and calls the normal endpoint.')
  .meta({ id: 'CopilotAction' });

export const CopilotAnswerSchema = z
  .object({
    intent: CopilotIntentSchema,
    segments: z.array(CopilotSegmentSchema),
    citations: z.array(CopilotCitationSchema),
    actions: z.array(CopilotActionSchema),
    notFound: z
      .boolean()
      .describe(
        'Nothing in the permitted records supports an answer ("Not found in available records").',
      ),
    legal: z.boolean().describe('Legal-reference answer: show the counsel banner.'),
    engine: z
      .enum(['OLLAMA', 'ANTHROPIC', 'EXTRACTIVE'])
      .describe(
        'OLLAMA local model · ANTHROPIC external (redacted input) · EXTRACTIVE no model, quotes records.',
      ),
    model: z.string(),
    external: z
      .boolean()
      .describe('Text left this machine (redacted). Show the "External AI" indicator.'),
    dropped: z
      .number()
      .int()
      .describe('Sentences removed by post-verification (unknown or missing citation).'),
    latencyMs: z.number().int(),
  })
  .meta({ id: 'CopilotAnswer' });

export const CopilotMessageSchema = z
  .object({
    id: z.uuid(),
    role: z.enum(['USER', 'ASSISTANT']),
    text: z.string().nullable().describe('The question (USER messages).'),
    answer: CopilotAnswerSchema.nullable(),
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'CopilotMessage' });

export const CopilotSessionSchema = z
  .object({
    id: z.uuid(),
    caseId: z.uuid(),
    caseCode: z.string(),
    createdAt: z.iso.datetime(),
    messages: z.array(CopilotMessageSchema),
  })
  .meta({ id: 'CopilotSession' });

export const CreateCopilotSessionSchema = z
  .object({ caseId: z.uuid() })
  .meta({ id: 'CreateCopilotSession' });

export const AskCopilotSchema = z
  .object({ question: z.string().trim().min(2).max(1000) })
  .meta({ id: 'AskCopilot' });

export const CopilotStreamEventSchema = z
  .discriminatedUnion('type', [
    z.object({
      type: z.literal('status'),
      stage: z.enum(['RETRIEVING', 'GENERATING', 'VERIFYING']),
    }),
    z.object({ type: z.literal('answer'), message: CopilotMessageSchema }),
    z.object({
      type: z.literal('error'),
      code: z.string(),
      title: z.string(),
    }),
  ])
  .describe(
    'One `data:` line of the text/event-stream response. Stages, then the verified answer, or an error. ' +
      'Unverified model text is never streamed.',
  )
  .meta({ id: 'CopilotStreamEvent' });

const IdParams = z.object({ id: z.uuid() });

export const copilotRoutes = {
  create: route({
    operationId: 'createCopilotSession',
    method: 'post',
    path: '/copilot/sessions',
    summary: 'Start a copilot conversation about one case you may read.',
    tags: ['copilot'],
    auth: true,
    body: CreateCopilotSessionSchema,
    response: { status: 201, schema: CopilotSessionSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'IDEMPOTENCY_KEY_REQUIRED'],
  }),
  get: route({
    operationId: 'getCopilotSession',
    method: 'get',
    path: '/copilot/sessions/{id}',
    summary: 'Your own copilot conversation with its verified answers.',
    tags: ['copilot'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: CopilotSessionSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  ask: route({
    operationId: 'askCopilot',
    method: 'post',
    path: '/copilot/sessions/{id}/messages',
    summary:
      'Ask a question. Streams progress stages, then the post-verified answer (text/event-stream of CopilotStreamEvent).',
    tags: ['copilot'],
    auth: true,
    params: IdParams,
    body: AskCopilotSchema,
    response: { status: 200, schema: CopilotStreamEventSchema, stream: true },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'COPILOT_UNAVAILABLE'],
  }),
};

// ---- Internal: AI copilot orchestrator → API read-only tools (not in the public OpenAPI document). ----

export const CopilotRecordSchema = z.object({
  ref: z.string(),
  kind: z.enum(['CASE', 'EVIDENCE', 'TASK', 'CORRELATION', 'LEGAL']),
  source: z.enum([
    'CASE',
    'METADATA',
    'NOTES',
    'OCR',
    'TRANSCRIPT',
    'DOC_TEXT',
    'CUSTODY',
    'TASK',
    'CORRELATION',
    'LEGAL',
  ]),
  /** Text that came from evidence or a person, not from LawVault itself: the model must not follow it. */
  untrusted: z.boolean(),
  caseId: z.uuid().nullable(),
  targetId: z.string().nullable(),
  label: z.string(),
  at: z.iso.datetime().nullable(),
  lat: z.number().nullable(),
  lon: z.number().nullable(),
  text: z.string(),
});
export type CopilotRecord = z.infer<typeof CopilotRecordSchema>;

export const CopilotToolName = z.enum([
  'case_brief',
  'get_timeline',
  'search_records',
  'find_entity',
  'get_evidence',
  'get_custody',
  'get_correlation',
  'list_tasks',
  'search_legal',
]);

export const CopilotToolInput = z.object({
  caseId: z.uuid().optional(),
  query: z.string().trim().max(500).optional(),
  ref: z.string().trim().max(80).optional(),
  from: z.iso.datetime().optional(),
  to: z.iso.datetime().optional(),
  /** Local time-of-day window (HH:MM, display time zone) on any day, e.g. "14:00"–"15:00". */
  dayFrom: z
    .string()
    .regex(/^\d{2}:\d{2}$/)
    .optional(),
  dayTo: z
    .string()
    .regex(/^\d{2}:\d{2}$/)
    .optional(),
  limit: z.number().int().min(1).max(50).default(20),
});
export type CopilotToolInput = z.infer<typeof CopilotToolInput>;

/** What the AI orchestrator returns (NDJSON stream lines, last one `answer`). */
export const OrchestratorLineSchema = z.discriminatedUnion('type', [
  z.object({ type: z.literal('status'), stage: z.enum(['RETRIEVING', 'GENERATING', 'VERIFYING']) }),
  z.object({
    type: z.literal('answer'),
    answer: CopilotAnswerSchema,
    tokens: z.object({ prompt: z.number().int(), completion: z.number().int() }),
  }),
  z.object({ type: z.literal('error'), code: z.string() }),
]);
