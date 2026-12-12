import { Injectable, Logger } from '@nestjs/common';
import { parseRange, sliceStream } from './range';
import { typeAgrees } from './sniff';
import type { z } from 'zod';
import { Problem, problems } from '../../common/problem';
import type { EvidenceListQuery } from '../../contracts';
import type {
  Evidence,
  EvidenceMetadata,
  IntegrityCheck,
  Prisma,
  StorageObject,
} from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { uuidv7 } from '../../infra/ids';
import type { Action, Actor, ResourceCtx } from '../../policy/policy';
import { AlertsService } from '../alerts/alerts.service';
import { ScanPort } from './scan';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, evidenceShared, type Meta } from '../cases/case-access.service';
import { LedgerService, SHREDDED } from '../ledger/ledger.service';
import { personRef } from '../cases/cases.service';
import { EvidenceVault, type CheckRecord } from '../storage/evidence-vault.service';
import { KeyService } from '../storage/ports';

type Trigger = 'ON_ACCESS' | 'MANUAL';

/** Evidence integrity from a round of checks: one fully verified copy is enough to produce the original. */
export function integrityFrom(checks: CheckRecord[]) {
  if (checks.some((c) => c.result === 'PASS')) return 'VERIFIED' as const;
  if (checks.some((c) => c.result === 'FAIL')) return 'MISMATCH' as const;
  return 'UNAVAILABLE' as const;
}

const storageStateFor = (r: CheckRecord['result']) =>
  r === 'PASS'
    ? ('HEALTHY' as const)
    : r === 'FAIL'
      ? ('CORRUPT' as const)
      : ('UNAVAILABLE' as const);

@Injectable()
export class EvidenceService {
  private readonly log = new Logger(EvidenceService.name);

  constructor(
    private readonly db: PrismaService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly vault: EvidenceVault,
    private readonly keys: KeyService,
    private readonly ledger: LedgerService,
    private readonly alerts: AlertsService,
    private readonly scanner: ScanPort,
  ) {}

  private async uploaders(ids: string[]) {
    const users = await this.db.user.findMany({
      where: { id: { in: [...new Set(ids)] } },
      include: { org: true },
    });
    return new Map(users.map((u) => [u.id, personRef(u)]));
  }

  private summary(e: Evidence, uploaders: Map<string, ReturnType<typeof personRef>>) {
    const uploadedBy = uploaders.get(e.uploadedById);
    if (!uploadedBy) throw new Error(`evidence ${e.id} has no uploader`);
    return {
      id: e.id,
      code: e.code,
      caseId: e.caseId,
      title: e.title,
      mediaType: e.mediaType,
      mimeType: e.mimeType,
      sizeBytes: Number(e.sizeBytes),
      sha256: e.sha256,
      originalFilename: e.originalFilename,
      sensitivity: e.sensitivity,
      status: e.status,
      integrity: e.integrity,
      lastVerifiedAt: e.lastVerifiedAt?.toISOString() ?? null,
      source: e.source,
      onLedger: !!e.registeredTxId,
      holderOrg: e.currentHolderOrg,
      uploadedBy,
      createdAt: e.createdAt.toISOString(),
    };
  }

  /** Summaries for evidence the caller already may see (used by the custody inbox). */
  async summaries(rows: Evidence[]) {
    const uploaders = await this.uploaders(rows.map((e) => e.uploadedById));
    return new Map(rows.map((e) => [e.id, this.summary(e, uploaders)]));
  }

  private checkView(c: IntegrityCheck & { storageObject: StorageObject | null }) {
    return {
      id: c.id,
      backend: c.storageObject?.backend ?? null,
      trigger: c.trigger,
      result: c.result,
      scope: c.scope as 'PLAINTEXT' | 'CIPHERTEXT',
      detail: c.detail,
      durationMs: c.durationMs,
      checkedAt: c.checkedAt.toISOString(),
    };
  }

  async list(actor: Actor, caseId: string, q: z.infer<typeof EvidenceListQuery>, meta: Meta) {
    await this.access.authorize(actor, 'evidence.viewMeta', caseId, meta);
    const where: Prisma.EvidenceWhereInput = {
      caseId,
      // Derivatives (keyframes, crops, heatmaps) are listed under their original's analysis, not here.
      kind: 'ORIGINAL',
      ...(q.type ? { mediaType: q.type } : {}),
      ...(q.source ? { source: q.source } : {}),
      ...(q.integrity ? { integrity: q.integrity } : {}),
      ...(q.q
        ? {
            OR: [
              { title: { contains: q.q, mode: 'insensitive' } },
              { code: { contains: q.q, mode: 'insensitive' } },
              { originalFilename: { contains: q.q, mode: 'insensitive' } },
            ],
          }
        : {}),
      ...(q.cursor ? { id: { lt: q.cursor } } : {}),
    };
    const rows = await this.db.evidence.findMany({
      where,
      orderBy: { id: 'desc' },
      take: q.limit + 1,
    });
    const page = rows.slice(0, q.limit);
    const uploaders = await this.uploaders(page.map((e) => e.uploadedById));
    return {
      items: page.map((e) => this.summary(e, uploaders)),
      nextCursor: rows.length > q.limit ? (page.at(-1)?.id ?? null) : null,
    };
  }

  /** Loads evidence and its case context; evidence-level facts refine the case-level policy context. */
  async load(actor: Actor, id: string) {
    const ev = await this.db.evidence.findUnique({
      where: { id },
      include: { metadata: true, storage: true, case: true },
    });
    if (!ev) throw problems.notFound('Evidence');
    const { ctx } = await this.access.load(actor, ev.caseId);
    // Sealed items open only under the caller's own approved, unexpired SEALED_ACCESS request (P3.1).
    const sealedAccess =
      ev.sensitivity === 'SEALED' &&
      !!(await this.db.approval.findFirst({
        where: {
          evidenceId: ev.id,
          kind: 'SEALED_ACCESS',
          requesterId: actor.userId,
          status: 'APPROVED',
          expiresAt: { gt: new Date() },
        },
        select: { id: true },
      }));
    const evCtx: ResourceCtx = {
      ...ctx,
      sharedWithActor: !!ctx.sharedWithActor || evidenceShared(actor, ev),
      isOwnCapture: ev.uploadedById === actor.userId,
      sensitivity: ev.sensitivity,
      ...(sealedAccess ? { approvalGranted: true } : {}),
    };
    const target = { resourceType: 'Evidence', resourceId: ev.id, caseId: ev.caseId };
    return { ev, ctx: evCtx, target };
  }

  async get(actor: Actor, id: string, meta: Meta) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, 'evidence.viewMeta', ctx, target, meta);
    await this.audit.record({
      ...actorFields(actor),
      action: 'evidence.viewMeta',
      ...target,
      result: 'ALLOW',
      ...meta,
    });
    const checks = await this.db.integrityCheck.findMany({
      where: { evidenceId: id },
      include: { storageObject: true },
      orderBy: { checkedAt: 'desc' },
      take: 10,
    });
    return this.detail(actor, ev, ev.metadata, ev.storage, checks, ctx);
  }

  private async detail(
    actor: Actor,
    ev: Evidence & { case: { code: string; status: string } },
    md: EvidenceMetadata | null,
    storage: StorageObject[],
    checks: Array<IntegrityCheck & { storageObject: StorageObject | null }>,
    ctx: ResourceCtx,
  ) {
    const uploaders = await this.uploaders([ev.uploadedById]);
    const malware = await this.malwareView(ev.id);
    return {
      ...this.summary(ev, uploaders),
      description: ev.description,
      caseCode: ev.case.code,
      caseStatus: ev.case.status as 'OPEN',
      metadata: {
        capturedAt:
          md?.capturedAt && md.capturedAtSource
            ? {
                value: md.capturedAt.toISOString(),
                source: md.capturedAtSource,
                uncertaintySec: md.capturedAtUncertaintySec,
              }
            : null,
        receivedAt: {
          value: (md?.receivedAt ?? ev.createdAt).toISOString(),
          source: 'SERVER' as const,
          uncertaintySec: null,
        },
        location:
          md && md.lat !== null && md.lon !== null
            ? { lat: md.lat, lon: md.lon, accuracyM: md.accuracyM, source: md.locationSource }
            : null,
        missingFields: md?.missingFields ?? [],
        userNotes: md?.userNotes ?? null,
        contentType: {
          detected: md?.detectedMimeType ?? null,
          agrees: typeAgrees(ev.mimeType, md?.detectedMimeType ?? null),
        },
      },
      storage: [...storage]
        .sort((a, b) => Number(b.isPrimary) - Number(a.isPrimary))
        .map((s) => ({
          backend: s.backend,
          isPrimary: s.isPrimary,
          locator: s.locator,
          ciphertextSha256: s.ciphertextSha256,
          state: s.state,
          lastVerifiedAt: s.lastVerifiedAt?.toISOString() ?? null,
        })),
      recentChecks: checks.map((c) => this.checkView(c)),
      malwareScan: malware,
      can: {
        viewContent:
          ev.integrity !== 'MISMATCH' &&
          ev.status !== 'DISPOSED' &&
          !malware?.blocked &&
          this.access.decide(actor, 'evidence.viewContent', ctx).allow,
        verify: this.access.decide(actor, 'evidence.viewMeta', ctx).allow,
        reviewMalware: this.access.decide(actor, 'malware.review', ctx).allow,
      },
    };
  }

  /** Persists a round of checks and the resulting copy/evidence states. */
  /** Latest scan with the latest decision on it; blocked = a detection nobody has released. */
  async malwareView(evidenceId: string) {
    const scan = await this.db.malwareScan.findFirst({
      where: { evidenceId },
      orderBy: { scannedAt: 'desc' },
    });
    if (!scan) return null;
    const review = await this.db.malwareReview.findFirst({
      where: { scanId: scan.id },
      orderBy: { createdAt: 'desc' },
    });
    const reviewer = review
      ? await this.db.user.findUnique({ where: { id: review.reviewerId }, select: { name: true } })
      : null;
    return {
      result: scan.result,
      engine: scan.engine,
      signature: scan.signature,
      reason: scan.reason,
      trigger: scan.trigger as 'INGEST' | 'ON_DEMAND',
      scannedAt: scan.scannedAt.toISOString(),
      review: review
        ? {
            decision: review.decision,
            reason: review.reason,
            reviewer: reviewer?.name ?? 'unknown',
            at: review.createdAt.toISOString(),
          }
        : null,
      blocked: scan.result === 'DETECTED' && review?.decision !== 'RELEASE',
    };
  }

  /** Supervisor: scan the original bytes again (policy-checked key release, verified copy only). */
  async rescan(actor: Actor, id: string, meta: Meta) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, 'malware.review', ctx, target, meta);
    if (ev.status === 'DISPOSED') throw new Problem(410, 'DISPOSED', 'Evidence was disposed');
    const dek = await this.releaseKey(actor, ev, 'MALWARE_SCAN', meta);
    const opened = await this.vault.openVerified(ev, dek);
    await this.record(actor, ev, opened.checks, 'ON_ACCESS');
    const stream = opened.stream;
    if (!stream || !opened.served)
      throw new Problem(
        503,
        'STORAGE_UNAVAILABLE',
        'Evidence storage unavailable',
        'No stored copy verified, so nothing was scanned.',
      );
    const r = await this.scanner.scan(() => stream);
    await this.db.malwareScan.create({
      data: {
        id: uuidv7(),
        evidenceId: ev.id,
        result: r.result,
        engine: r.engine,
        signature: r.result === 'DETECTED' ? r.signature : null,
        reason: r.result === 'NOT_SCANNED' ? r.reason : null,
        trigger: 'ON_DEMAND',
        actorUserId: actor.userId,
      },
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'malware.scan',
      ...target,
      result: 'ALLOW',
      reason: r.result,
      ...meta,
    });
    return this.malwareView(ev.id);
  }

  /** Supervisor decision on the latest detection. Appended; the item itself is never touched. */
  async reviewMalware(
    actor: Actor,
    id: string,
    input: { decision: 'RELEASE' | 'KEEP_BLOCKED'; reason: string },
    meta: Meta,
  ) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, 'malware.review', ctx, target, meta);
    const scan = await this.db.malwareScan.findFirst({
      where: { evidenceId: ev.id },
      orderBy: { scannedAt: 'desc' },
    });
    if (scan?.result !== 'DETECTED')
      throw new Problem(
        409,
        'NOTHING_TO_REVIEW',
        'No detection to review',
        'The latest scan of this item did not flag it.',
      );
    await this.db.$transaction(async (tx) => {
      await tx.malwareReview.create({
        data: {
          id: uuidv7(),
          evidenceId: ev.id,
          scanId: scan.id,
          decision: input.decision,
          reason: input.reason,
          reviewerId: actor.userId,
        },
      });
      await this.audit.record(
        {
          ...actorFields(actor),
          action: 'malware.review',
          ...target,
          result: 'ALLOW',
          reason: `${input.decision} · ${input.reason}`.slice(0, 500),
          ...meta,
        },
        tx,
      );
    });
    return this.malwareView(ev.id);
  }

  /** Loads an evidence item and enforces content access (used for extracted content, P2.3). */
  async authorizeContent(actor: Actor, id: string, meta: Meta) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, 'evidence.viewContent', ctx, target, meta);
    return ev;
  }

  /** Loads an evidence item and enforces one policy action on it. */
  async authorizeAction(actor: Actor, id: string, action: Action, meta: Meta) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, action, ctx, target, meta);
    return ev;
  }

  private async record(actor: Actor, ev: Evidence, checks: CheckRecord[], trigger: Trigger) {
    const now = new Date();
    const integrity = integrityFrom(checks);
    await this.db.$transaction(async (tx) => {
      for (const c of checks) {
        await tx.integrityCheck.create({
          data: {
            id: uuidv7(),
            evidenceId: ev.id,
            storageObjectId: c.storageObjectId,
            trigger,
            result: c.result,
            computedSha256: c.computedSha256,
            scope: c.scope,
            detail: c.detail,
            durationMs: c.durationMs,
            actorUserId: actor.userId,
            checkedAt: now,
          },
        });
        await tx.storageObject.update({
          where: { id: c.storageObjectId },
          data: {
            state: storageStateFor(c.result),
            ...(c.result === 'PASS' ? { lastVerifiedAt: now } : {}),
          },
        });
      }
      await tx.evidence.update({
        where: { id: ev.id },
        data: { integrity, ...(integrity === 'VERIFIED' ? { lastVerifiedAt: now } : {}) },
      });
    });
    // Integrity FAIL → CRITICAL alert (spec §11.7), once per transition into MISMATCH.
    if (integrity === 'MISMATCH' && ev.integrity !== 'MISMATCH')
      await this.alerts.raise({
        severity: 'CRITICAL',
        kind: 'INTEGRITY_MISMATCH',
        message: `${ev.code}: no stored copy matches the registered SHA-256; content blocked, escalate`,
        dedupeKey: `integrity:${ev.id}:${now.getTime()}`,
        caseId: ev.caseId,
        evidenceId: ev.id,
        notifyCaseLead: true,
        details: { trigger, failed: checks.filter((c) => c.result === 'FAIL').length },
      });
    return integrity;
  }

  private async releaseKey(
    actor: Actor,
    ev: Evidence & { storage: StorageObject[] },
    reason: string,
    meta: Meta,
  ) {
    const so = ev.storage.find((s) => s.isPrimary) ?? ev.storage[0];
    if (!so) throw new Problem(503, 'STORAGE_UNAVAILABLE', 'No stored copy is recorded');
    if (ev.shreddedAt || so.dekWrapped === SHREDDED)
      throw new Problem(
        410,
        'DISPOSED',
        'Evidence was disposed',
        'Its content keys were destroyed; the content can no longer be opened.',
      );
    // Spec §10.3: every key release is audited as a decision, never with key material.
    await this.audit.record({
      ...actorFields(actor),
      action: 'KEY_RELEASE',
      resourceType: 'Evidence',
      resourceId: ev.id,
      caseId: ev.caseId,
      result: 'ALLOW',
      reason,
      ...meta,
    });
    try {
      return await this.keys.unwrap(ev.caseId, so.dekWrapped);
    } catch (e) {
      // The key service refused or is down. This is about availability, not integrity: the stored bytes are
      // untouched and nothing is overwritten. The error carries the status code only, never key material.
      this.log.error(`key release for ${ev.code} failed: ${(e as Error).message}`);
      throw new Problem(
        503,
        'KEY_UNAVAILABLE',
        'Content key unavailable',
        'The key service could not release this item’s content key. The stored copy is unaffected; ' +
          'ask an administrator to check the key service.',
      );
    }
  }

  /**
   * Verify-then-serve. Returns the plaintext stream of the first copy that fully verified, plus the facts the
   * controller sends as headers. Blocks content when no copy verifies.
   */
  /**
   * Decrypted original bytes, or one byte range of them (`range` = the request's Range and If-Range headers).
   * The whole stored copy is verified before anything is sent, also for a range.
   */
  async content(
    actor: Actor,
    id: string,
    meta: Meta,
    range: { header?: string; ifRange?: string } = {},
  ) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, 'evidence.viewContent', ctx, target, meta);
    if (ev.status === 'DISPOSED') throw new Problem(410, 'DISPOSED', 'Evidence was disposed');
    if ((await this.malwareView(ev.id))?.blocked) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'evidence.viewContent',
        ...target,
        result: 'DENY',
        reason: 'MALWARE_REVIEW_PENDING',
        ...meta,
      });
      throw new Problem(
        423,
        'MALWARE_REVIEW_PENDING',
        'Download blocked: flagged by the malware scanner',
        'A supervisor must review the detection before the file can be opened. The item is unchanged.',
      );
    }
    if (ev.integrity === 'MISMATCH')
      throw new Problem(
        409,
        'INTEGRITY_MISMATCH',
        'Integrity check failed',
        'No stored copy matches the registered fingerprint. Content is blocked; run a verification.',
      );
    const size = Number(ev.sizeBytes);
    const etag = `"${ev.sha256}"`;
    const asked = parseRange(range.header, size, etag, range.ifRange);
    if (asked === 'unsatisfiable')
      throw new Problem(
        416,
        'RANGE_NOT_SATISFIABLE',
        'Range not satisfiable',
        `The file is ${size} bytes.`,
        undefined,
        { 'content-range': `bytes */${size}` },
      );
    const dek = await this.releaseKey(actor, ev, 'VIEW_CONTENT', meta);
    const opened = await this.vault.openVerified(ev, dek);
    const integrity = await this.record(actor, ev, opened.checks, 'ON_ACCESS');
    if (!opened.stream || !opened.served) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'evidence.viewContent',
        ...target,
        result: 'ERROR',
        reason: integrity,
        ...meta,
      });
      throw integrity === 'MISMATCH'
        ? new Problem(
            409,
            'INTEGRITY_MISMATCH',
            'Integrity check failed',
            'No stored copy matches the registered fingerprint.',
          )
        : new Problem(
            503,
            'STORAGE_UNAVAILABLE',
            'Evidence storage unavailable',
            'No stored copy could be read. Try again later.',
          );
    }
    await this.audit.record({
      ...actorFields(actor),
      action: 'evidence.viewContent',
      ...target,
      result: 'ALLOW',
      reason: `SERVED_FROM_${opened.served.backend}`,
      ...meta,
    });
    return {
      stream: asked ? sliceStream(opened.stream, asked) : opened.stream,
      range: asked,
      watermark: ev.sensitivity === 'NORMAL' ? null : await this.watermark(actor, meta),
      mimeType: ev.mimeType,
      size,
      etag,
      sha256: ev.sha256,
      servedFrom: opened.served.backend,
      filename: ev.originalFilename,
    };
  }

  /**
   * Viewer watermark for RESTRICTED/SEALED previews (spec §11.5): name, username, the server's access time and the
   * request reference that ties it to the audit record. Shown over the preview by the clients; it attributes a
   * screenshot, it cannot stop someone copying bytes they were allowed to receive.
   */
  private async watermark(actor: Actor, meta: Meta) {
    const u = await this.db.user.findUnique({
      where: { id: actor.userId },
      select: { name: true, username: true },
    });
    const at = new Date().toISOString().slice(0, 16).replace('T', ' ');
    return [
      u ? `${u.name} (${u.username})` : actor.userId,
      `${at} UTC`,
      `ref ${meta.requestId ?? '-'}`,
    ].join(' · ');
  }

  /**
   * A manual verification by the holder organisation is also recorded on the ledger (spec §9.5). A FAIL is recorded
   * only with the plaintext hash that was actually computed; UNAVAILABLE outcomes are not ledger facts.
   */
  private async recordOnLedger(actor: Actor, ev: Evidence, checks: CheckRecord[]) {
    if (!ev.registeredTxId || ev.currentHolderOrg !== actor.org) return;
    const pass = checks.some((c) => c.result === 'PASS');
    const failed = checks.find(
      (c) => c.result === 'FAIL' && c.scope === 'PLAINTEXT' && c.computedSha256,
    );
    if (!pass && !failed) return;
    await this.db.$transaction((tx) =>
      this.ledger.enqueue(tx, {
        org: actor.org,
        fn: 'RecordIntegrityCheck',
        evidenceId: ev.id,
        createdById: actor.userId,
        payload: {
          actor: { userId: actor.userId, role: actor.roles[0] },
          evidenceId: ev.id,
          result: pass ? 'PASS' : 'FAIL',
          computedSha256: pass ? ev.sha256 : failed?.computedSha256,
        },
      }),
    );
    void this.ledger.drain();
  }

  async verify(actor: Actor, id: string, meta: Meta) {
    const { ev, ctx, target } = await this.load(actor, id);
    await this.access.enforce(actor, 'evidence.viewMeta', ctx, target, meta);
    const dek = await this.releaseKey(actor, ev, 'VERIFY', meta);
    let checks: CheckRecord[];
    try {
      checks = await this.vault.verifyAll(ev, dek);
    } finally {
      dek.fill(0);
    }
    const integrity = await this.record(actor, ev, checks, 'MANUAL');
    await this.recordOnLedger(actor, ev, checks);
    await this.audit.record({
      ...actorFields(actor),
      action: 'evidence.verify',
      ...target,
      result: 'ALLOW',
      reason: integrity,
      ...meta,
    });
    const rows = await this.db.integrityCheck.findMany({
      where: { evidenceId: id, trigger: 'MANUAL' },
      include: { storageObject: true },
      orderBy: { checkedAt: 'desc' },
      take: checks.length,
    });
    return { integrity, checks: rows.map((c) => this.checkView(c)) };
  }
}
