import { Injectable } from '@nestjs/common';
import type { z } from 'zod';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import type { CreateUploadRequest } from '../../contracts';
import type { Prisma, Upload } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { RedisService } from '../../infra/redis.service';
import { uuidv7 } from '../../infra/ids';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';
import { IngestService } from './ingest.service';
import { Quarantine, QuarantineKeyLost } from './quarantine';

export const TUS_PREFIX = '/api/v1/uploads/tus/';

export const uploadView = (u: Upload) => ({
  id: u.id,
  caseId: u.caseId,
  uploadUrl: `${TUS_PREFIX}${u.id}`,
  state: u.state,
  offset: Number(u.offset),
  sizeBytes: Number(u.declaredSize),
  evidenceId: u.evidenceId,
  failureCode: u.failureCode,
  expiresAt: u.expiresAt.toISOString(),
});

/** Failures a fresh upload of the same bytes can fix. */
const REOPENABLE = new Set(['EXPIRED', 'STORAGE_UNAVAILABLE', 'READBACK_FAILED']);

@Injectable()
export class UploadsService {
  constructor(
    private readonly db: PrismaService,
    private readonly redis: RedisService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly quarantine: Quarantine,
    private readonly ingest: IngestService,
  ) {}

  async create(
    actor: Actor,
    caseId: string,
    input: z.infer<typeof CreateUploadRequest>,
    meta: Meta,
    /** Device-signed capture this upload carries (P2.1); `link` stores its record in the same transaction. */
    capture?: {
      id: string;
      link: (uploadId: string, tx: Prisma.TransactionClient) => Promise<void>;
    },
  ) {
    const { case: c } = await this.access.authorize(actor, 'evidence.upload', caseId, meta, {
      originOrg: actor.org,
    });
    if (c.status === 'CLOSED' || c.status === 'ARCHIVED')
      throw problems.conflict(
        'CASE_CLOSED',
        'Evidence cannot be added to a closed or archived case.',
      );
    const max = config().UPLOAD_MAX_BYTES;
    if (input.sizeBytes > max)
      throw new Problem(413, 'UPLOAD_TOO_LARGE', 'File too large', `The limit is ${max} bytes.`);
    const ttl = config().UPLOAD_TTL_SEC;
    const id = uuidv7();
    const up = await this.db.$transaction(async (tx) => {
      const u = await tx.upload.create({
        data: {
          id,
          captureId: capture?.id ?? null,
          caseId,
          userId: actor.userId,
          filename: input.filename,
          mimeType: input.mimeType.toLowerCase(),
          title: input.title ?? input.filename,
          description: input.description ?? null,
          sensitivity: input.sensitivity,
          declaredSha256: input.sha256,
          declaredSize: BigInt(input.sizeBytes),
          expiresAt: new Date(Date.now() + ttl * 1000),
        },
      });
      if (capture) await capture.link(id, tx);
      return u;
    });
    await this.quarantine.create(id, ttl);
    await this.audit.record({
      ...actorFields(actor),
      action: 'upload.create',
      resourceType: 'Upload',
      resourceId: id,
      caseId,
      result: 'ALLOW',
      ...meta,
    });
    // An empty file is complete as soon as it is declared.
    if (input.sizeBytes === 0) return uploadView(await this.complete(up));
    return uploadView(up);
  }

  /**
   * Give a declared upload a fresh start when it expired or failed for a reason that says nothing about the
   * bytes (P2.2: a signed capture is declared once, so its upload is reused rather than replaced). Integrity
   * failures (hash/size mismatch) are final and returned unchanged.
   */
  async reopenIfStale(id: string) {
    const up = await this.db.upload.findUniqueOrThrow({ where: { id } });
    const stale =
      (up.state === 'RECEIVING' && up.expiresAt < new Date()) ||
      (up.state === 'FAILED' && REOPENABLE.has(up.failureCode ?? ''));
    if (!stale) return up;
    const ttl = config().UPLOAD_TTL_SEC;
    const n = await this.db.upload.updateMany({
      where: { id, state: up.state, offset: up.offset },
      data: {
        state: 'RECEIVING',
        offset: 0n,
        failureCode: null,
        expiresAt: new Date(Date.now() + ttl * 1000),
      },
    });
    if (n.count === 1) {
      await this.quarantine.remove(id).catch(() => undefined);
      await this.quarantine.create(id, ttl);
    }
    return this.db.upload.findUniqueOrThrow({ where: { id } });
  }

  private async own(actor: Actor, id: string) {
    const up = await this.db.upload.findUnique({ where: { id } });
    if (!up || up.userId !== actor.userId) throw problems.notFound('Upload');
    return up;
  }

  async get(actor: Actor, id: string) {
    return uploadView(await this.own(actor, id));
  }

  /** tus HEAD: how much the server has. */
  async head(actor: Actor, id: string) {
    const up = await this.own(actor, id);
    if (up.state === 'RECEIVING' && up.expiresAt < new Date())
      throw new Problem(410, 'UPLOAD_EXPIRED', 'Upload expired');
    return { offset: Number(up.offset), length: Number(up.declaredSize), state: up.state };
  }

  /** tus PATCH: append bytes at the stated offset. */
  async append(actor: Actor, id: string, offset: number, body: AsyncIterable<Uint8Array>) {
    const up = await this.own(actor, id);
    if (up.state !== 'RECEIVING')
      throw problems.conflict('UPLOAD_NOT_RECEIVING', `Upload is ${up.state.toLowerCase()}.`);
    if (up.expiresAt < new Date()) throw new Problem(410, 'UPLOAD_EXPIRED', 'Upload expired');
    if (offset !== Number(up.offset))
      throw problems.conflict('OFFSET_MISMATCH', `Server offset is ${up.offset}.`);
    const lockKey = `lv:upload:lock:${id}`;
    if ((await this.redis.set(lockKey, '1', 'EX', 3600, 'NX')) !== 'OK')
      throw new Problem(423, 'UPLOAD_LOCKED', 'Another request is writing to this upload');
    try {
      const size = Number(up.declaredSize);
      let r: Awaited<ReturnType<Quarantine['append']>>;
      try {
        r = await this.quarantine.append(id, offset, size, body);
      } catch (e) {
        if (e instanceof QuarantineKeyLost) {
          await this.db.upload.update({
            where: { id },
            data: { state: 'FAILED', failureCode: 'EXPIRED' },
          });
          throw new Problem(410, 'UPLOAD_EXPIRED', 'Upload expired');
        }
        throw e;
      }
      const updated = await this.db.upload.update({
        where: { id },
        data: { offset: BigInt(r.offset) },
      });
      // The client's stream broke part-way: what was written is kept; the client resumes after a HEAD.
      if (r.error) throw r.error;
      if (r.overflow) {
        await this.db.upload.update({
          where: { id },
          data: { state: 'FAILED', failureCode: 'SIZE_MISMATCH' },
        });
        await this.quarantine.remove(id);
        throw new Problem(413, 'UPLOAD_TOO_LARGE', 'More bytes than declared');
      }
      if (r.offset === size) await this.complete(updated);
      return r.offset;
    } finally {
      await this.redis.del(lockKey);
    }
  }

  private async complete(up: Upload) {
    const moved = await this.db.upload.updateMany({
      where: { id: up.id, state: 'RECEIVING' },
      data: { state: 'FINALIZING' },
    });
    if (moved.count === 1) void this.ingest.start(up.id);
    return { ...up, state: 'FINALIZING' as const };
  }
}
