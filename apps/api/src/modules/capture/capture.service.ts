import { Injectable, Logger, type OnApplicationBootstrap } from '@nestjs/common';
import canonicalize from 'canonicalize';
import { createHash, createPublicKey, randomBytes, verify as verifySig } from 'node:crypto';
import type { z } from 'zod';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import type {
  CreateCaptureRequest,
  EnrollCodeRequest,
  RegisterDeviceRequest,
} from '../../contracts';
import type { Device } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, evidenceShared, type Meta } from '../cases/case-access.service';
import { uploadView, UploadsService } from '../evidence/uploads.service';
import { LedgerService } from '../ledger/ledger.service';
import { checkAttestation, loadGoogleRoots, type PinnedRoot } from './attestation/attestation';
import { AttestationStatusList } from './attestation/status-list';
import { TsaPort } from './tsa';

// Unambiguous alphabet for codes read off a screen (no 0/O, 1/I/L).
const CODE_ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
const hashCode = (code: string) =>
  createHash('sha256').update(code.replaceAll(/[\s-]/g, '').toUpperCase()).digest('hex');

export const deviceView = (d: Device, userName = '') => ({
  id: d.id,
  userId: d.userId,
  userName,
  platform: d.platform as 'ANDROID' | 'IOS' | 'DEV',
  model: d.model,
  securityLevel: d.securityLevel,
  status: d.status,
  attestationNote: d.attestationNote,
  attestationState: d.attestationState,
  registeredTxId: d.registeredTxId,
  revokedAt: d.revokedAt?.toISOString() ?? null,
  revokedReason: d.revokedReason,
  createdAt: d.createdAt.toISOString(),
});

@Injectable()
export class CaptureService implements OnApplicationBootstrap {
  private readonly log = new Logger(CaptureService.name);
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly access: CaseAccess,
    private readonly uploads: UploadsService,
    private readonly ledger: LedgerService,
    private readonly tsa: TsaPort,
    private readonly attestationStatus: AttestationStatusList,
  ) {}

  onApplicationBootstrap() {
    // Not fatal: e.g. on `make up` the API starts before migrations run; the next start re-checks.
    setTimeout(
      () =>
        void this.recheckAttestations().catch((e: Error) =>
          this.log.warn(`attestation re-check skipped: ${e.message.split('\n')[0]}`),
        ),
      5_000,
    ).unref();
  }

  /**
   * Devices enrolled before the Google roots were pinned have no attestation state. Judge their stored chains once.
   * A chain refused now (broken, revoked, expired) is left unjudged and logged for a supervisor to look at: the
   * device is not revoked automatically, and it is never marked verified.
   */
  async recheckAttestations() {
    const rows = await this.db.device.findMany({ where: { attestationState: null } });
    if (rows.length === 0) return { checked: 0, refused: 0 };
    const status = await this.attestationStatus.get();
    let refused = 0;
    for (const d of rows) {
      try {
        const r = checkAttestation(
          d.publicKeyPem,
          d.attestationChain,
          this.attestationRoots(),
          status,
        );
        await this.db.device.update({
          where: { id: d.id },
          data: { attestationState: r.state, attestationNote: r.note },
        });
      } catch (e) {
        refused++;
        this.log.warn(
          `device ${d.id}: stored attestation chain refused on re-check: ${(e as Problem).detail ?? 'error'}`,
        );
      }
    }
    this.log.log(`attestation re-check: ${rows.length - refused} judged, ${refused} refused`);
    return { checked: rows.length, refused };
  }

  private roots: PinnedRoot[] | null = null;
  /** Test seam: the pinned Google roots unless replaced. */
  attestationRoots(): PinnedRoot[] {
    return (this.roots ??= loadGoogleRoots());
  }

  // ---- devices -----------------------------------------------------------------------------------------------------

  async issueEnrollCode(actor: Actor, input: z.infer<typeof EnrollCodeRequest>, meta: Meta) {
    const target = { resourceType: 'User', resourceId: input.userId };
    if (!actor.roles.includes('SUPERVISOR')) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'device.enrollCode',
        ...target,
        result: 'DENY',
        reason: 'NOT_SUPERVISOR',
        ...meta,
      });
      throw problems.forbidden('NOT_SUPERVISOR');
    }
    const user = await this.db.user.findUnique({
      where: { id: input.userId },
      include: { org: true },
    });
    if (!user || user.org.code !== actor.org || user.status !== 'ACTIVE')
      throw problems.notFound('User');
    const bytes = randomBytes(8);
    const code = [...bytes].map((b) => CODE_ALPHABET[b % CODE_ALPHABET.length]).join('');
    const expiresAt = new Date(Date.now() + config().DEVICE_ENROLL_TTL_SEC * 1000);
    await this.db.deviceEnrollCode.create({
      data: {
        id: uuidv7(),
        codeHash: hashCode(code),
        userId: user.id,
        issuedById: actor.userId,
        expiresAt,
      },
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'device.enrollCode',
      ...target,
      result: 'ALLOW',
      ...meta,
    });
    return {
      code: `${code.slice(0, 4)}-${code.slice(4)}`,
      userId: user.id,
      expiresAt: expiresAt.toISOString(),
    };
  }

  async enrollableUsers(actor: Actor) {
    if (!actor.roles.includes('SUPERVISOR')) throw problems.forbidden('NOT_SUPERVISOR');
    const users = await this.db.user.findMany({
      where: {
        status: 'ACTIVE',
        org: { code: actor.org },
        roles: { hasSome: ['FIELD_OFFICER', 'INVESTIGATOR', 'FORENSIC_ANALYST', 'SUPERVISOR'] },
      },
      select: { id: true, name: true, username: true },
      orderBy: { name: 'asc' },
    });
    return { items: users };
  }

  async register(actor: Actor, input: z.infer<typeof RegisterDeviceRequest>, meta: Meta) {
    const deny = async (code: string, title: string, detail: string) => {
      await this.audit.record({
        ...actorFields(actor),
        action: 'device.register',
        resourceType: 'Device',
        result: 'DENY',
        reason: code,
        ...meta,
      });
      return new Problem(422, code, title, detail);
    };
    const enrol = await this.db.deviceEnrollCode.findUnique({
      where: { codeHash: hashCode(input.enrollCode) },
    });
    if (!enrol || enrol.usedAt || enrol.expiresAt < new Date() || enrol.userId !== actor.userId)
      throw await deny(
        'ENROLL_CODE_INVALID',
        'Enrolment code not valid',
        'Ask your supervisor for a new code; codes are single use and expire.',
      );
    if (actor.org === 'COURT') throw problems.forbidden('COURT_CANNOT_CAPTURE');
    let spki: string;
    try {
      const key = createPublicKey(input.publicKeyPem);
      if (key.asymmetricKeyType !== 'ec' || key.asymmetricKeyDetails?.namedCurve !== 'prime256v1')
        throw new Error('not P-256');
      spki = key.export({ type: 'spki', format: 'pem' }).toString();
    } catch {
      throw await deny(
        'KEY_INVALID',
        'Signing key not accepted',
        'The device key must be an EC P-256 public key (SPKI PEM).',
      );
    }
    if (input.securityLevel === 'SOFTWARE' && config().NODE_ENV === 'production')
      throw await deny(
        'KEY_INVALID',
        'Hardware key required',
        'Software keys are accepted in development only.',
      );
    let att;
    try {
      att = checkAttestation(
        spki,
        input.attestationChain,
        this.attestationRoots(),
        input.attestationChain.length ? await this.attestationStatus.get() : null,
      );
    } catch (e) {
      if (e instanceof Problem) throw await deny(e.code, e.message, e.detail ?? '');
      throw e;
    }
    if (
      input.platform === 'ANDROID' &&
      att.state !== 'ROOT_VERIFIED' &&
      config().NODE_ENV === 'production'
    )
      throw await deny(
        'KEY_INVALID',
        'Attestation not verified',
        'An Android device must send an attestation chain that ends in a Google attestation root.',
      );
    const note = att.note;

    const id = uuidv7();
    const outboxId = await this.db.$transaction(async (tx) => {
      const used = await tx.deviceEnrollCode.updateMany({
        where: { id: enrol.id, usedAt: null },
        data: { usedAt: new Date(), deviceId: id },
      });
      if (used.count !== 1)
        throw new Problem(
          422,
          'ENROLL_CODE_INVALID',
          'Enrolment code not valid',
          'This code was just used.',
        );
      await tx.device.create({
        data: {
          id,
          userId: actor.userId,
          orgCode: actor.org,
          platform: input.platform,
          model: input.model,
          publicKeyPem: spki,
          attestationChain: input.attestationChain,
          attestationNote: note,
          attestationState: att.state,
          securityLevel: input.securityLevel,
        },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'device.register',
          resourceType: 'Device',
          resourceId: id,
          result: 'ALLOW',
          ...meta,
        },
        tx,
      );
      return this.ledger.enqueue(tx, {
        org: actor.org,
        fn: 'RegisterDevice',
        createdById: actor.userId,
        payload: {
          id,
          ownerUserId: actor.userId,
          publicKeyPem: spki,
          attestationSummary: `${input.platform} ${input.securityLevel}: ${note}`.slice(0, 2000),
        },
      });
    });
    await this.ledger.settle(outboxId);
    return this.view(id);
  }

  async list(actor: Actor) {
    const where = actor.roles.includes('SUPERVISOR')
      ? { orgCode: actor.org }
      : { userId: actor.userId };
    const rows = await this.db.device.findMany({
      where,
      orderBy: { createdAt: 'desc' },
    });
    const users = await this.db.user.findMany({
      where: { id: { in: [...new Set(rows.map((r) => r.userId))] } },
      select: { id: true, name: true },
    });
    const name = new Map(users.map((u) => [u.id, u.name]));
    return { items: rows.map((r) => deviceView(r, name.get(r.userId))) };
  }

  async revoke(actor: Actor, id: string, reason: string, meta: Meta) {
    const d = await this.db.device.findUnique({ where: { id } });
    const allowed =
      d &&
      (d.userId === actor.userId ||
        (actor.roles.includes('SUPERVISOR') && d.orgCode === actor.org));
    if (!d || !allowed) throw problems.notFound('Device');
    if (d.status === 'REVOKED')
      throw problems.conflict('ALREADY_REVOKED', 'This device is already revoked.');
    // Revocation takes effect in the API at once; the ledger registry follows through the outbox.
    await this.db.$transaction(async (tx) => {
      await tx.device.update({
        where: { id },
        data: { status: 'REVOKED', revokedAt: new Date(), revokedReason: reason },
      });
      await this.ledger.enqueue(tx, {
        org: d.orgCode,
        fn: 'RevokeDevice',
        createdById: actor.userId,
        payload: { id, reason },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'device.revoke',
          resourceType: 'Device',
          resourceId: id,
          result: 'ALLOW',
          reason,
          ...meta,
        },
        tx,
      );
    });
    void this.ledger.drain();
    return this.view(id);
  }

  private async view(id: string) {
    const d = await this.db.device.findUniqueOrThrow({ where: { id } });
    const u = await this.db.user.findUnique({ where: { id: d.userId }, select: { name: true } });
    return deviceView(d, u?.name);
  }

  // ---- captures ----------------------------------------------------------------------------------------------------

  /** Returns the created (or replayed) upload and whether it already existed. */
  async create(actor: Actor, input: z.infer<typeof CreateCaptureRequest>, meta: Meta) {
    const m = input.manifest;
    const target = { resourceType: 'Capture', resourceId: input.captureId, caseId: input.caseId };
    const refuse = async (status: number, code: string, title: string, detail: string) => {
      await this.audit.record({
        ...actorFields(actor),
        action: 'capture.create',
        ...target,
        result: 'DENY',
        reason: code,
        ...meta,
      });
      return new Problem(status, code, title, detail);
    };

    const device = await this.db.device.findUnique({ where: { id: input.deviceId } });
    if (!device || device.userId !== actor.userId || device.status !== 'ACTIVE')
      throw await refuse(
        403,
        'DEVICE_NOT_TRUSTED',
        'Device not trusted',
        'This device is not enrolled for you, is revoked, or is not yet on the ledger.',
      );

    const jcs = Buffer.from(canonicalize(m) ?? '', 'utf8');
    const manifestSha256 = createHash('sha256').update(jcs).digest('hex');
    const existing = await this.db.captureRecord.findUnique({ where: { id: input.captureId } });
    if (existing) {
      if (existing.deviceId !== device.id || existing.manifestSha256 !== manifestSha256)
        throw problems.conflict(
          'CAPTURE_CONFLICT',
          'This capture id was already used with a different manifest.',
        );
      const up = await this.uploads.reopenIfStale(existing.uploadId);
      return {
        replay: true,
        body: { captureId: existing.id, manifestSha256, upload: uploadView(up) },
      };
    }

    let sigOk = false;
    try {
      sigOk = verifySig(
        'sha256',
        jcs,
        device.publicKeyPem,
        Buffer.from(input.manifestSignature, 'base64'),
      );
    } catch {
      sigOk = false;
    }
    if (!sigOk)
      throw await refuse(
        422,
        'SIGNATURE_INVALID',
        'Signature does not match',
        'The manifest was changed after signing or was not signed by this device.',
      );
    if (
      m.captureId !== input.captureId ||
      m.deviceId !== device.id ||
      m.userId !== actor.userId ||
      m.caseId !== input.caseId ||
      (m.taskId ?? undefined) !== input.taskId
    )
      throw await refuse(
        422,
        'MANIFEST_MISMATCH',
        'Manifest does not match the request',
        'Capture, device, user, case and task must be the ones in the signed manifest.',
      );

    const up = await this.uploads.create(
      actor,
      input.caseId,
      {
        filename: m.file.originalName,
        mimeType: m.file.mimeType,
        sizeBytes: m.file.sizeBytes,
        sha256: m.file.sha256,
        title: m.file.originalName,
        description: m.notes ?? undefined,
        sensitivity: 'NORMAL',
      },
      meta,
      {
        id: input.captureId,
        link: async (uploadId, tx) => {
          await tx.captureRecord.create({
            data: {
              id: input.captureId,
              deviceId: device.id,
              userId: actor.userId,
              caseId: input.caseId,
              taskId: input.taskId ?? null,
              manifest: m,
              manifestSha256,
              manifestSignature: input.manifestSignature,
              uploadId,
            },
          });
        },
      },
    );
    return { replay: false, body: { captureId: input.captureId, manifestSha256, upload: up } };
  }

  async status(actor: Actor, captureId: string) {
    const c = await this.db.captureRecord.findUnique({ where: { id: captureId } });
    if (!c || c.userId !== actor.userId) throw problems.notFound('Capture');
    const up = await this.db.upload.findUniqueOrThrow({ where: { id: c.uploadId } });
    const ev = up.evidenceId
      ? await this.db.evidence.findUnique({ where: { id: up.evidenceId } })
      : null;
    const tsa = ev ? await this.db.tsaToken.findUnique({ where: { evidenceId: ev.id } }) : null;
    return {
      captureId,
      upload: uploadView(up),
      evidenceId: ev?.id ?? null,
      evidenceCode: ev?.code ?? null,
      onLedger: !!ev?.registeredTxId,
      tsa: tsa
        ? { genTime: tsa.genTime.toISOString(), tsaName: tsa.tsaName, verified: tsa.verified }
        : null,
    };
  }

  async tsaCheck(actor: Actor, evidenceId: string, meta: Meta) {
    const ev = await this.db.evidence.findUnique({ where: { id: evidenceId } });
    if (!ev) throw problems.notFound('Evidence');
    const { ctx } = await this.access.load(actor, ev.caseId);
    await this.access.enforce(
      actor,
      'evidence.viewMeta',
      {
        ...ctx,
        sharedWithActor: !!ctx.sharedWithActor || evidenceShared(actor, ev),
        sensitivity: ev.sensitivity,
      },
      { resourceType: 'Evidence', resourceId: ev.id, caseId: ev.caseId },
      meta,
    );
    const t = await this.db.tsaToken.findUnique({ where: { evidenceId } });
    if (!t) throw problems.notFound('Timestamp token');
    let verified = false;
    let detail: string | null = null;
    try {
      this.tsa.check(Buffer.from(t.tokenDer), ev.sha256);
      verified = true;
    } catch (e) {
      detail = (e as Error).message;
    }
    return {
      evidenceId,
      sha256: ev.sha256,
      tsaName: t.tsaName,
      genTime: t.genTime.toISOString(),
      tokenSha256: t.tokenSha256,
      verified,
      detail,
    };
  }
}
