// Legal corpus and retrieval (P3.3, spec §14). A review aid over the stored official text, not legal advice.
import { z } from 'zod';
import { IdParams } from './common';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const LegalActSchema = z
  .string()
  .regex(/^[A-Z]{2,8}$/)
  .describe('Act code as registered: BNS, BNSS, BSA, IPC, CRPC or IEA.');

export const LegalSourceSchema = z
  .object({
    key: z.string(),
    act: z.string(),
    title: z.string(),
    sourceUrl: z.string(),
    fileSha256: z.string(),
    versionNote: z.string(),
    retrievedAt: z.iso.datetime(),
    ingestedAt: z.iso.datetime(),
    sectionCount: z.number().int(),
  })
  .meta({ id: 'LegalSource' });

export const LegalSourceListSchema = z
  .object({ items: z.array(LegalSourceSchema), mappingCount: z.number().int() })
  .meta({ id: 'LegalSourceList' });

const Provenance = z.object({
  sourceKey: z.string(),
  versionNote: z.string(),
  fileSha256: z.string(),
  sourceUrl: z.string(),
});

export const LegalHitSchema = z
  .object({
    act: z.string(),
    section: z.string(),
    subsection: z.string().nullable(),
    citation: z.string().describe('Exact citation, e.g. "BNS §303(2)".'),
    title: z.string(),
    chapter: z.string().nullable(),
    excerpt: z
      .string()
      .describe(
        'Quoted from the stored text; matched words are wrapped in ⟦ ⟧ (render as plain text).',
      ),
    matchedTerms: z.array(z.string()),
    score: z.number().describe('Rank-fusion score; only meaningful within one result list.'),
    source: Provenance,
  })
  .meta({ id: 'LegalHit' });

export const LegalSearchQuery = z.object({
  q: z.string().trim().min(2).max(500),
  act: LegalActSchema.optional(),
  limit: z.coerce.number().int().min(1).max(50).default(10),
});

export const LegalSearchResultSchema = z
  .object({
    items: z.array(LegalHitSchema),
    corpusEmpty: z.boolean().describe('No official text has been ingested yet.'),
  })
  .meta({ id: 'LegalSearchResult' });

export const LegalSectionParams = z.object({
  act: z
    .string()
    .regex(/^[A-Z]{2,8}$/)
    .describe('BNS, BNSS, BSA, IPC, CRPC or IEA.'),
  section: z.string().regex(/^\d{1,3}[A-Z]{0,3}$/),
});

export const LegalSectionSchema = z
  .object({
    act: z.string(),
    section: z.string(),
    citation: z.string(),
    title: z.string(),
    chapter: z.string().nullable(),
    parts: z.array(z.object({ subsection: z.string().nullable(), text: z.string() })),
    source: Provenance,
    mapsFrom: z.array(
      z.object({ act: z.string(), section: z.string(), note: z.string().nullable() }),
    ),
    mapsTo: z.array(
      z.object({ act: z.string(), section: z.string(), note: z.string().nullable() }),
    ),
  })
  .meta({ id: 'LegalSection' });

export const LegalMapQuery = z.object({
  old: z
    .string()
    .regex(/^[A-Z]{2,8}-\d{1,3}[A-Z]{0,3}$/i, 'e.g. IPC-302')
    .describe('Legacy section, e.g. IPC-302, CRPC-154, IEA-65B.'),
});

export const LegalMappingSchema = z
  .object({
    from: z.object({ act: z.string(), section: z.string() }),
    targets: z.array(
      z.object({
        act: z.string(),
        section: z.string(),
        citation: z.string(),
        note: z.string().nullable(),
        title: z.string().nullable().describe('Null when that Act is not ingested yet.'),
      }),
    ),
    source: Provenance.nullable(),
  })
  .meta({ id: 'LegalMapping' });

export const LegalSuggestRequest = z
  .object({
    text: z
      .string()
      .trim()
      .min(10)
      .max(5000)
      .optional()
      .describe(
        'Facts to match (FIR text, evidence summary). Defaults to the case title and description.',
      ),
    acts: z.array(LegalActSchema).max(6).optional().describe('Defaults to BNS, BNSS and BSA.'),
  })
  .meta({ id: 'LegalSuggestRequest' });

export const LegalSuggestionSchema = z
  .object({
    items: z.array(LegalHitSchema),
    lowConfidence: z.boolean(),
    notice: z.string(),
    corpusEmpty: z.boolean(),
    droppedUncited: z
      .number()
      .int()
      .describe(
        'Candidates removed because the cited section is not in the stored corpus (expected 0).',
      ),
  })
  .meta({ id: 'LegalSuggestion' });

export const legalRoutes = {
  sources: route({
    operationId: 'listLegalSources',
    method: 'get',
    path: '/legal/sources',
    summary: 'Ingested official texts with their source URL, version note and file SHA-256.',
    tags: ['legal'],
    auth: true,
    response: { status: 200, schema: LegalSourceListSchema },
    errors: AUTHED,
  }),
  search: route({
    operationId: 'searchLegal',
    method: 'get',
    path: '/legal/search',
    summary:
      'Search the stored sections (citation lookup, full text and title similarity, rank-fused).',
    tags: ['legal'],
    auth: true,
    query: LegalSearchQuery,
    response: { status: 200, schema: LegalSearchResultSchema },
    errors: [...AUTHED, 'VALIDATION_FAILED'],
  }),
  section: route({
    operationId: 'getLegalSection',
    method: 'get',
    path: '/legal/sections/{act}/{section}',
    summary: 'One section as stored, with its source and old↔new correspondences.',
    tags: ['legal'],
    auth: true,
    params: LegalSectionParams,
    response: { status: 200, schema: LegalSectionSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  map: route({
    operationId: 'mapLegacySection',
    method: 'get',
    path: '/legal/map',
    summary: 'New sections that correspond to a legacy IPC / CrPC / Evidence Act section.',
    tags: ['legal'],
    auth: true,
    query: LegalMapQuery,
    response: { status: 200, schema: LegalMappingSchema },
    errors: [...AUTHED, 'VALIDATION_FAILED'],
  }),
  suggest: route({
    operationId: 'suggestLegalSections',
    method: 'post',
    path: '/cases/{id}/legal/suggest',
    summary:
      'Candidate sections for a case, each with an exact citation and quoted excerpt. Suggestion for review.',
    tags: ['legal'],
    auth: true,
    params: IdParams,
    body: LegalSuggestRequest,
    response: { status: 200, schema: LegalSuggestionSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED'],
  }),
};
