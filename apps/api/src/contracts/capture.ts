// Secure capture (P2.1, spec §11.9, §12.1): device enrolment and signed capture manifests.
import { z } from 'zod';
import { IdParams } from './common';
import { UploadSessionSchema } from './evidence';
import { route } from './registry';

const Sha256 = z.string().regex(/^[0-9a-f]{64}$/, 'lowercase hex SHA-256');
const AUTHED = ['UNAUTHENTICATED', 'FORBIDDEN', 'MFA_REQUIRED'];

export const KeySecurityLevelSchema = z
  .enum(['STRONGBOX', 'TEE', 'SECURE_ENCLAVE', 'SOFTWARE'])
  .meta({ id: 'KeySecurityLevel' });
export const DeviceStatusSchema = z
  .enum(['PENDING_LEDGER', 'ACTIVE', 'REVOKED'])
  .describe(
    'PENDING_LEDGER: saved, waiting for the ledger registry; captures are accepted once ACTIVE.',
  )
  .meta({ id: 'DeviceStatus' });

export const DeviceSchema = z
  .object({
    id: z.uuid(),
    userId: z.uuid(),
    userName: z.string(),
    platform: z.enum(['ANDROID', 'IOS', 'DEV']),
    model: z.string(),
    securityLevel: KeySecurityLevelSchema,
    status: DeviceStatusSchema,
    attestationNote: z
      .string()
      .describe('What was checked about the key attestation, in plain words.'),
    attestationState: z
      .enum(['ROOT_VERIFIED', 'UNKNOWN_ROOT', 'NO_CHAIN'])
      .nullable()
      .describe(
        'ROOT_VERIFIED: the chain ends in a pinned Google attestation root. UNKNOWN_ROOT: consistent but not ' +
          'a Google root. NO_CHAIN: none sent. null: enrolled before the roots were pinned, not re-checked.',
      ),
    registeredTxId: z.string().nullable(),
    revokedAt: z.iso.datetime().nullable(),
    revokedReason: z.string().nullable(),
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'Device' });

export const DeviceListSchema = z
  .object({ items: z.array(DeviceSchema) })
  .meta({ id: 'DeviceList' });

export const EnrollCodeRequest = z
  .object({ userId: z.uuid().describe('The officer who will enrol a phone with this code.') })
  .meta({ id: 'EnrollCodeRequest' });

export const EnrollCodeSchema = z
  .object({
    code: z.string().describe('Shown once; give it to the officer. Single use.'),
    userId: z.uuid(),
    expiresAt: z.iso.datetime(),
  })
  .meta({ id: 'EnrollCode' });

export const EnrollableUsersSchema = z
  .object({
    items: z.array(z.object({ id: z.uuid(), name: z.string(), username: z.string() })),
  })
  .meta({ id: 'EnrollableUsers' });

export const RegisterDeviceRequest = z
  .object({
    enrollCode: z.string().trim().min(6).max(20),
    platform: z.enum(['ANDROID', 'IOS', 'DEV']),
    model: z.string().trim().min(1).max(120),
    /** SPKI PEM of the hardware-backed P-256 signing key. */
    publicKeyPem: z.string().min(100).max(4000),
    /** Android key attestation chain (PEM, leaf first); empty on iOS. */
    attestationChain: z.array(z.string().max(8000)).max(10),
    securityLevel: KeySecurityLevelSchema,
  })
  .meta({ id: 'RegisterDeviceRequest' });

export const RevokeDeviceQuery = z.object({ reason: z.string().trim().min(3).max(1000) });

export const CaptureManifestSchema = z
  .object({
    v: z.number().int().min(1).max(1).describe('Manifest format version (1).'),
    captureId: z.uuid(),
    deviceId: z.uuid(),
    userId: z.uuid(),
    caseId: z.uuid(),
    taskId: z.string().max(100).nullable(),
    file: z.object({
      sha256: Sha256,
      sizeBytes: z.number().int().min(0),
      mimeType: z.string().max(127),
      originalName: z.string().min(1).max(255),
    }),
    capturedAt: z.object({ value: z.iso.datetime({ offset: true }), source: z.enum(['DEVICE']) }),
    deviceClockOffsetSec: z.number().int().nullable(),
    location: z.union([
      z.object({
        lat: z.number().min(-90).max(90),
        lon: z.number().min(-180).max(180),
        accuracyM: z.number().min(0),
        source: z.enum(['GPS', 'NETWORK']),
        fixAgeSec: z.number().int().min(0),
      }),
      z.object({ source: z.literal('NONE') }),
    ]),
    captureMode: z.enum(['PHOTO', 'VIDEO', 'AUDIO', 'FILE']),
    notes: z.string().max(2000).nullable(),
    missingFields: z.array(z.string().max(40)).max(20),
    appVersion: z.string().max(40),
  })
  .meta({ id: 'CaptureManifest' });

export type CaptureManifest = z.infer<typeof CaptureManifestSchema>;

export const CreateCaptureRequest = z
  .object({
    captureId: z.uuid(),
    deviceId: z.uuid(),
    manifest: CaptureManifestSchema,
    /** Base64 DER ECDSA P-256/SHA-256 signature over the JCS (RFC 8785) bytes of `manifest`. */
    manifestSignature: z.string().min(8).max(200),
    caseId: z.uuid(),
    taskId: z.string().max(100).optional(),
  })
  .meta({ id: 'CreateCaptureRequest' });

export const CaptureCreatedSchema = z
  .object({ captureId: z.uuid(), manifestSha256: Sha256, upload: UploadSessionSchema })
  .meta({ id: 'CaptureCreated' });

export const CaptureStatusSchema = z
  .object({
    captureId: z.uuid(),
    upload: UploadSessionSchema,
    evidenceId: z.uuid().nullable(),
    evidenceCode: z.string().nullable(),
    onLedger: z.boolean(),
    tsa: z
      .object({ genTime: z.iso.datetime(), tsaName: z.string(), verified: z.boolean() })
      .nullable(),
  })
  .meta({ id: 'CaptureStatus' });

export const TsaCheckSchema = z
  .object({
    evidenceId: z.uuid(),
    sha256: Sha256,
    tsaName: z.string(),
    genTime: z.iso.datetime(),
    tokenSha256: Sha256,
    verified: z.boolean().describe('Re-verified now against the configured TSA CA.'),
    detail: z.string().nullable(),
  })
  .meta({ id: 'TsaCheck' });

export const CaptureIdParams = z.object({ captureId: z.uuid() });

export const captureRoutes = {
  issueEnrollCode: route({
    operationId: 'issueDeviceEnrollCode',
    method: 'post',
    path: '/devices/enroll-code',
    summary: 'Supervisor: one-time code an officer of the same org uses to enrol a phone.',
    tags: ['devices'],
    auth: true,
    body: EnrollCodeRequest,
    response: { status: 201, schema: EnrollCodeSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED'],
  }),
  enrollableUsers: route({
    operationId: 'listEnrollableUsers',
    method: 'get',
    path: '/devices/enrollable-users',
    summary: 'Supervisor: active officers of the same org who may enrol a capture phone.',
    tags: ['devices'],
    auth: true,
    response: { status: 200, schema: EnrollableUsersSchema },
    errors: AUTHED,
  }),
  registerDevice: route({
    operationId: 'registerDevice',
    method: 'post',
    path: '/devices/register',
    summary:
      "Enrol this phone's hardware-backed P-256 key (recorded in the ledger device registry).",
    tags: ['devices'],
    auth: true,
    body: RegisterDeviceRequest,
    response: { status: 201, schema: DeviceSchema },
    errors: [...AUTHED, 'VALIDATION_FAILED', 'ENROLL_CODE_INVALID', 'KEY_INVALID'],
  }),
  listDevices: route({
    operationId: 'listDevices',
    method: 'get',
    path: '/devices',
    summary: "Own devices; supervisors see their org's devices.",
    tags: ['devices'],
    auth: true,
    response: { status: 200, schema: DeviceListSchema },
    errors: AUTHED,
  }),
  revokeDevice: route({
    operationId: 'revokeDevice',
    method: 'delete',
    path: '/devices/{id}',
    summary: 'Revoke a device (owner or org supervisor). Captures from it are refused at once.',
    tags: ['devices'],
    auth: true,
    params: IdParams,
    query: RevokeDeviceQuery,
    response: { status: 200, schema: DeviceSchema },
    errors: [...AUTHED, 'NOT_FOUND', 'VALIDATION_FAILED', 'ALREADY_REVOKED'],
  }),
  createCapture: route({
    operationId: 'createCapture',
    method: 'post',
    path: '/captures',
    summary:
      'Declare a device-signed capture; returns a tus upload for its bytes. Idempotent on captureId ' +
      '(200 with the same upload when replayed).',
    tags: ['captures'],
    auth: true,
    body: CreateCaptureRequest,
    response: { status: 201, schema: CaptureCreatedSchema },
    errors: [
      ...AUTHED,
      'NOT_FOUND',
      'VALIDATION_FAILED',
      'DEVICE_NOT_TRUSTED',
      'SIGNATURE_INVALID',
      'MANIFEST_MISMATCH',
      'CAPTURE_CONFLICT',
      'CASE_CLOSED',
      'UPLOAD_TOO_LARGE',
    ],
  }),
  captureStatus: route({
    operationId: 'getCaptureStatus',
    method: 'get',
    path: '/captures/{captureId}/status',
    summary: 'Upload, sealing, TSA and ledger progress of a capture.',
    tags: ['captures'],
    auth: true,
    params: CaptureIdParams,
    response: { status: 200, schema: CaptureStatusSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
  tsaCheck: route({
    operationId: 'checkEvidenceTsa',
    method: 'get',
    path: '/evidence/{id}/tsa',
    summary: 'Re-verify the RFC 3161 timestamp token stored for an item.',
    tags: ['evidence'],
    auth: true,
    params: IdParams,
    response: { status: 200, schema: TsaCheckSchema },
    errors: [...AUTHED, 'NOT_FOUND'],
  }),
};
