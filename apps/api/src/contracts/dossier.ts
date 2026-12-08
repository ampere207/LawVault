// Case dossier (P3.5, spec §15): a signed PDF plus a signed manifest, both registered on the ledger.
// A dossier supports court-readiness; it does not decide admissibility.
import { z } from 'zod';
import { PublicAnchorProofSchema } from './anchors';
import { PersonRefSchema } from './cases';
import { route } from './registry';

const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];
const sha = z.string().regex(/^[0-9a-f]{64}$/);

export const DossierStatusSchema = z
  .enum(['REGISTERING', 'REGISTERED', 'FAILED'])
  .describe('REGISTERING: RegisterDossier is queued for the ledger. FAILED: the ledger refused it.')
  .meta({ id: 'DossierStatus' });

export const DossierSchema = z
  .object({
    id: z.uuid(),
    code: z.string().describe('LV-DOS-YYYY-NNNN'),
    caseId: z.uuid(),
    status: DossierStatusSchema,
    evidenceCount: z.number().int(),
    ruleSet: z.string(),
    generator: z.string(),
    contentSha256: sha.describe('SHA-256 of the JCS-canonical model the PDF was rendered from.'),
    pdfSha256: sha,
    pdfSize: z.number().int(),
    manifestSha256: sha.describe('SHA-256 of the JCS-canonical manifest (registered and signed).'),
    keyId: z.string().describe('Ed25519 manifest-signing key id (see /public/keys).'),
    signerCertSha256: sha.describe(
      'SHA-256 of the PAdES signing certificate (LawVault demo CA, not a CCA-licensed CA).',
    ),
    blockers: z.number().int(),
    warnings: z.number().int(),
    tsa: z
      .object({ name: z.string(), genTime: z.iso.datetime() })
      .nullable()
      .describe('RFC 3161 timestamp over contentSha256; null when no TSA answered.'),
    registeredTxId: z.string().nullable(),
    registeredAt: z.iso.datetime().nullable(),
    createdBy: PersonRefSchema.nullable(),
    createdAt: z.iso.datetime(),
    verifyUrl: z.string().describe('Verify-portal link printed as the cover QR code.'),
  })
  .meta({ id: 'Dossier' });

export const DossierListSchema = z
  .object({ items: z.array(DossierSchema) })
  .meta({ id: 'DossierList' });

export const CreateDossierRequest = z
  .object({
    evidenceIds: z
      .array(z.uuid())
      .min(1)
      .max(1000)
      .optional()
      .describe('Items to include; default every item of the case that has not been disposed.'),
  })
  .meta({ id: 'CreateDossierRequest' });

const ManifestItem = z.object({
  evidenceId: z.uuid(),
  code: z.string(),
  sha256: sha,
  ledgerTx: z.string().nullable(),
  custodyEvents: z.number().int(),
  lastCustodySeq: z.number().int(),
  anchor: z
    .object({
      batchId: z.number().int(),
      root: z.string(),
      network: z.enum(['polygon-amoy', 'opentimestamps']),
      tx: z.string().nullable(),
    })
    .nullable()
    .describe('Public anchor batch covering the item registration, if published when generated.'),
});

export const DossierManifestSchema = z
  .object({
    format: z.literal('lawvault-dossier-manifest/1'),
    dossierId: z.uuid(),
    code: z.string(),
    caseCode: z.string(),
    generatedAt: z.iso.datetime(),
    generator: z.string(),
    ruleSet: z.string(),
    contentSha256: sha,
    pdfSha256: sha,
    signerCertSha256: sha,
    tsa: z.object({ name: z.string(), genTime: z.iso.datetime(), tokenSha256: sha }).nullable(),
    items: z.array(ManifestItem),
    warnings: z.array(
      z.object({
        rule: z.string(),
        severity: z.enum(['INFO', 'WARN', 'BLOCKER']),
        evidenceIds: z.array(z.uuid()),
      }),
    ),
  })
  .meta({ id: 'DossierManifest' });

/** dossier-manifest.json as handed to a recipient: the manifest plus its detached Ed25519 signature. */
export const DossierManifestFileSchema = z
  .object({
    manifest: DossierManifestSchema,
    signature: z.object({
      alg: z.literal('Ed25519'),
      kid: z.string(),
      value: z.string().describe('base64url signature over the JCS-canonical manifest bytes.'),
    }),
  })
  .meta({ id: 'DossierManifestFile' });

/** Public (spec §15.4): registered facts about a dossier, no case content. */
export const PublicDossierVerificationSchema = z
  .object({
    kind: z.enum(['DOSSIER']),
    code: z.string(),
    generatedAt: z.iso.datetime(),
    evidenceCount: z.number().int(),
    pdfSha256: sha,
    manifestSha256: sha,
    keyId: z.string(),
    signerCertSha256: sha,
    blockers: z.number().int(),
    warnings: z.number().int(),
    ledger: z.object({
      state: z
        .enum(['CONFIRMED', 'DIFFERS', 'UNAVAILABLE', 'NOT_REGISTERED'])
        .describe('CONFIRMED: the ledger record holds these PDF and manifest hashes right now.'),
      txId: z.string().nullable(),
    }),
    anchor: PublicAnchorProofSchema.nullable().describe(
      'Inclusion proof of the dossier registration in a public anchor batch; null until batched.',
    ),
  })
  .meta({ id: 'PublicDossierVerification' });

const IdParams = z.object({ id: z.uuid() });

export const dossierRoutes = {
  create: route({
    operationId: 'createDossier',
    method: 'post',
    path: '/cases/{id}/dossiers',
    summary:
      'Generate a dossier: Typst PDF (PAdES-signed), signed manifest, encrypted storage, ledger registration. ' +
      'Send an Idempotency-Key header.',
    tags: ['dossier'],
    auth: true,
    params: IdParams,
    body: CreateDossierRequest,
    response: { status: 201, schema: DossierSchema },
    errors: [
      ...AUTHED,
      'NOT_FOUND',
      'VALIDATION_FAILED',
      'NO_EVIDENCE',
      'RENDERER_UNAVAILABLE',
      'STORAGE_UNAVAILABLE',
    ],
  }),
  list: route({
    operationId: 'listDossiers',
    method: 'get',
    path: '/cases/{id}/dossiers',
    summary: 'Dossiers generated for a case, newest first.',
    tags: ['dossier'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: DossierListSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  get: route({
    operationId: 'getDossier',
    method: 'get',
    path: '/dossiers/{id}',
    summary: 'One dossier.',
    tags: ['dossier'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: DossierSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  pdf: route({
    operationId: 'getDossierPdf',
    method: 'get',
    path: '/dossiers/{id}/pdf',
    summary:
      'The signed PDF, served only after the stored copy decrypts and matches pdfSha256 ' +
      '(X-Dossier-Sha256 carries it for re-hashing).',
    tags: ['dossier'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: null, binary: true },
    errors: [...AUTHED, 'NOT_FOUND', 'INTEGRITY_MISMATCH', 'STORAGE_UNAVAILABLE'],
  }),
  manifest: route({
    operationId: 'getDossierManifest',
    method: 'get',
    path: '/dossiers/{id}/manifest',
    summary: 'dossier-manifest.json: the manifest and its Ed25519 signature.',
    tags: ['dossier'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: DossierManifestFileSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  verify: route({
    operationId: 'publicVerifyDossier',
    method: 'get',
    path: '/public/dossiers/verify/{token}',
    summary:
      'Public (no login, rate-limited): registered hashes of the dossier a QR token names, checked against the ledger.',
    tags: ['public'],
    auth: false,
    params: z.object({ token: z.string().min(20).max(1400) }),
    response: { status: 200, schema: PublicDossierVerificationSchema },
    errors: ['TOKEN_INVALID', 'RATE_LIMITED'],
  }),
};
