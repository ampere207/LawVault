// Procedural compliance checker and BSA s.63 certificates (P3.4, spec §14.4–§14.5).
// A review aid: rule results are flags for a person to act on, not legal conclusions.
import { z } from 'zod';
import { PersonRefSchema } from './cases';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const LegalRefSchema = z
  .object({
    citation: z.string().describe('e.g. "BNSS §105".'),
    act: z.string(),
    section: z.string(),
    subsection: z.string().nullable(),
    title: z
      .string()
      .nullable()
      .describe('Stored title; null when that section is not in the corpus.'),
    inCorpus: z.boolean(),
    sourceKey: z.string().nullable(),
    versionNote: z.string().nullable(),
  })
  .meta({ id: 'LegalRef' });

export const ComplianceResultSchema = z
  .object({
    ruleId: z.string(),
    title: z.string(),
    severity: z.enum(['INFO', 'WARN', 'BLOCKER']),
    status: z
      .enum(['PASS', 'FLAG', 'NOT_EVALUATED'])
      .describe('NOT_EVALUATED: LawVault lacks the data to decide; a person must.'),
    legalRef: LegalRefSchema.nullable().describe('null for procedural (non-statutory) rules.'),
    message: z.string(),
    remediation: z.string(),
    findings: z.array(
      z.object({
        evidenceIds: z.array(z.uuid()),
        taskIds: z.array(z.uuid()),
        detail: z.string(),
      }),
    ),
    verifiedByCounsel: z.boolean(),
  })
  .meta({ id: 'ComplianceResult' });

export const ComplianceReportSchema = z
  .object({
    caseId: z.uuid(),
    ruleSet: z.string(),
    evaluatedAt: z.iso.datetime(),
    summary: z.object({
      blockers: z.number().int(),
      warnings: z.number().int(),
      info: z.number().int(),
      notEvaluated: z.number().int(),
      passed: z.number().int(),
    }),
    results: z.array(ComplianceResultSchema),
    notice: z.string(),
  })
  .meta({ id: 'ComplianceReport' });

export const Sec63PartSchema = z.enum(['A', 'B']).meta({ id: 'Sec63Part' });
export const Sec63StatusSchema = z.enum(['DRAFT', 'FINAL']).meta({ id: 'Sec63Status' });
/** Field values: text, date and time fields in `text`; ticked options of multi fields in `ticks`. */
export const Sec63ValuesSchema = z
  .object({
    text: z.record(z.string(), z.string().max(4000)),
    ticks: z.record(z.string(), z.array(z.string().max(100)).max(20)),
  })
  .meta({ id: 'Sec63Values' });

export const Sec63FieldSchema = z
  .object({
    key: z.string(),
    label: z.string(),
    type: z.enum(['text', 'multi', 'date', 'time']),
    required: z.boolean(),
    options: z.array(z.string()).nullable(),
    requiredWhen: z.record(z.string(), z.string()).nullable(),
    suggested: z
      .object({
        text: z.string().nullable(),
        ticks: z.array(z.string()).nullable(),
        source: z.string(),
      })
      .nullable()
      .describe(
        'Auto-filled from the register, device record or ledger; null = the signer must fill it.',
      ),
  })
  .meta({ id: 'Sec63Field' });

export const Sec63VersionSchema = z
  .object({
    version: z.number().int(),
    status: Sec63StatusSchema,
    templateVersion: z.string(),
    fields: Sec63ValuesSchema,
    contentSha256: z.string(),
    author: PersonRefSchema.nullable(),
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'Sec63Version' });

export const Sec63CertificateSchema = z
  .object({
    evidenceId: z.uuid(),
    evidenceCode: z.string(),
    part: Sec63PartSchema,
    template: z.object({
      version: z.string(),
      reference: z.string(),
      sourceKey: z.string(),
      sourceSha256: z.string(),
      heading: z.array(z.string()),
      title: z.string(),
      filledBy: z.string(),
      lines: z.array(z.string()).describe('Printed lines; {key} marks a blank.'),
    }),
    fields: z.array(Sec63FieldSchema),
    context: z.array(z.object({ label: z.string(), value: z.string(), source: z.string() })),
    latest: Sec63VersionSchema.nullable(),
    history: z.array(Sec63VersionSchema.pick({ version: true, status: true, createdAt: true })),
    canEdit: z.boolean(),
    notice: z.string(),
  })
  .meta({ id: 'Sec63Certificate' });

export const SaveSec63Request = z
  .object({
    fields: Sec63ValuesSchema,
    status: Sec63StatusSchema.describe(
      'FINAL: the text is ready for the named person to sign on paper. Needs every required field.',
    ),
    baseVersion: z
      .number()
      .int()
      .min(0)
      .describe('Latest version the editor started from (0 if none); a stale base is refused.'),
  })
  .meta({ id: 'SaveSec63Request' });

const CertParams = z.object({ id: z.uuid(), part: Sec63PartSchema });

export const complianceRoutes = {
  report: route({
    operationId: 'getCaseCompliance',
    method: 'get',
    path: '/cases/{id}/compliance',
    summary:
      'Evaluate the procedural compliance rules for a case (flags for review, not legal advice).',
    tags: ['legal'],
    auth: true,
    params: z.object({ id: z.uuid() }),
    response: { status: 200, schema: ComplianceReportSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  certificate: route({
    operationId: 'getSec63Certificate',
    method: 'get',
    path: '/evidence/{id}/sec63/{part}',
    summary:
      'BSA s.63 Schedule certificate part for an item: template, auto-filled suggestions, latest saved version.',
    tags: ['legal'],
    auth: true,
    params: CertParams,
    response: { status: 200, schema: Sec63CertificateSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  save: route({
    operationId: 'saveSec63Certificate',
    method: 'post',
    path: '/evidence/{id}/sec63/{part}',
    summary:
      'Save a new version of a certificate part. LawVault never signs: FINAL marks it ready for the person to sign.',
    tags: ['legal'],
    auth: true,
    params: CertParams,
    body: SaveSec63Request,
    response: { status: 201, schema: Sec63CertificateSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'STALE_VERSION', 'SEC63_INCOMPLETE'],
  }),
};
