import { z } from 'zod';
import { PublicAnchorProofSchema } from './anchors';
import { MediaTypeSchema } from './evidence';
import { route } from './registry';

export const QrIssueSchema = z
  .object({
    token: z.string(),
    url: z.string().describe('Public verify-portal link to encode in the QR code.'),
  })
  .meta({ id: 'QrIssue' });

/** Spec §15.4: what is registered — no names, locations or content. */
export const PublicVerificationSchema = z
  .object({
    kind: z.enum(['EVIDENCE']),
    code: z.string(),
    mediaType: MediaTypeSchema,
    sizeBytes: z.number().int(),
    sha256: z.string(),
    registeredAt: z.iso.datetime().nullable(),
    ledger: z.object({
      state: z
        .enum(['CONFIRMED', 'DIFFERS', 'UNAVAILABLE', 'NOT_REGISTERED'])
        .describe('CONFIRMED: the ledger record holds this SHA-256 right now.'),
      txId: z.string().nullable(),
    }),
    custodyEventCount: z.number().int(),
    lastIntegrityCheck: z
      .object({ result: z.enum(['PASS', 'FAIL', 'UNAVAILABLE']), checkedAt: z.iso.datetime() })
      .nullable(),
    integrity: z.enum(['VERIFIED', 'UNVERIFIED', 'MISMATCH', 'UNAVAILABLE']),
    anchor: PublicAnchorProofSchema.nullable().describe(
      'Inclusion proof of the registration event in a public anchor batch; null until batched.',
    ),
  })
  .meta({ id: 'PublicVerification' });

export const PublicKeysSchema = z
  .object({
    keys: z.array(
      z.object({
        kid: z.string(),
        alg: z.literal('Ed25519'),
        publicKey: z.string().describe('Raw 32-byte key, base64url.'),
        use: z.enum(['qr', 'dossier']),
      }),
    ),
  })
  .meta({ id: 'PublicKeys' });

export const TokenParams = z.object({ token: z.string().min(20).max(1400) });

export const verificationRoutes = {
  issue: route({
    operationId: 'issueEvidenceQr',
    method: 'post',
    path: '/evidence/{id}/qr',
    summary: 'Signed, PII-free QR token and verify-portal link for an item on the ledger.',
    tags: ['verification'],
    auth: true,
    params: z.object({ id: z.uuid() }),
    response: { status: 200, schema: QrIssueSchema },
    errors: ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED', 'NOT_FOUND', 'NOT_ON_LEDGER'],
  }),
  verify: route({
    operationId: 'publicVerify',
    method: 'get',
    path: '/public/verify/{token}',
    summary:
      'Public (no login, rate-limited): registered facts for a QR token, checked against the ledger.',
    tags: ['public'],
    auth: false,
    params: TokenParams,
    response: { status: 200, schema: PublicVerificationSchema },
    errors: ['TOKEN_INVALID', 'RATE_LIMITED'],
  }),
  keys: route({
    operationId: 'publicKeys',
    method: 'get',
    path: '/public/keys',
    summary:
      'Public keys that sign QR tokens and dossier manifests, so verifiers can check them themselves.',
    tags: ['public'],
    auth: false,
    response: { status: 200, schema: PublicKeysSchema },
    errors: ['RATE_LIMITED'],
  }),
};
