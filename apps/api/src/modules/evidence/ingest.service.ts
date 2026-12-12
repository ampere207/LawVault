import { Injectable, Logger, type OnApplicationBootstrap } from '@nestjs/common';
import { createHash } from 'node:crypto';
import { PrismaService } from '../../infra/prisma.service';
import { uuidv7 } from '../../infra/ids';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess } from '../cases/case-access.service';
import { nextCode } from '../cases/codes';
import { LedgerService } from '../ledger/ledger.service';
import { EvidenceVault, ReadBackFailed } from '../storage/evidence-vault.service';
import { AnalysisQueue } from './analysis-queue';
import { StoreUnavailable } from '../storage/ports';
import { TsaPort, type TsaStamp } from '../capture/tsa';
import type { CaptureManifest } from '../../contracts';
import { Quarantine, QuarantineKeyLost } from './quarantine';
import { ScanPort } from './scan';
import { AlertsService } from '../alerts/alerts.service';
import { detectType, SNIFF_BYTES } from './sniff';

export function mediaTypeOf(mime: string) {
  const m = mime.toLowerCase();
  if (m.startsWith('image/')) return 'IMAGE' as const;
  if (m.startsWith('video/')) return 'VIDEO' as const;
  if (m.startsWith('audio/')) return 'AUDIO' as const;
  if (
    m === 'application/pdf' ||
    m === 'text/plain' ||
    m === 'application/rtf' ||
    m.startsWith('application/msword') ||
    m.startsWith('application/vnd.openxmlformats-officedocument') ||
    m.startsWith('application/vnd.oasis.opendocument')
  )
    return 'DOCUMENT' as const;
  return 'OTHER' as const;
}

class IngestFailure extends Error {
  constructor(readonly code: string) {
    super(code);
  }
}

/**
 * Finalizes a completed upload into evidence (spec §10.4 write path):
 * re-hash the quarantined bytes against the client's declared SHA-256 → seal as LVENC1 under a new DEK → store on
 * primary and replica → read back and verify → only then create the Evidence row (status RECEIVED) together with a
 * RegisterEvidence outbox row; the evidence is on the ledger (IN_CUSTODY) once that commits. Runs in the background;
 * clients poll the upload status.
 */
@Injectable()
export class IngestService implements OnApplicationBootstrap {
  private readonly log = new Logger('IngestService');
  private readonly running = new Map<string, Promise<void>>();

  constructor(
    private readonly db: PrismaService,
    private readonly quarantine: Quarantine,
    private readonly vault: EvidenceVault,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly ledger: LedgerService,
    private readonly tsa: TsaPort,
    private readonly analysis: AnalysisQueue,
    private readonly scanner: ScanPort,
    private readonly alerts: AlertsService,
  ) {}

  /** Resume uploads that were finalizing when the process stopped. */
  onApplicationBootstrap() {
    setImmediate(() => {
      void this.db.upload
        .findMany({ where: { state: 'FINALIZING' }, select: { id: true } })
        .then((rows) => rows.forEach((r) => this.start(r.id)))
        .catch((e: unknown) => this.log.error(`resume failed: ${(e as Error).message}`));
    });
  }

  start(uploadId: string): Promise<void> {
    let p = this.running.get(uploadId);
    if (!p) {
      p = this.finalize(uploadId).finally(() => this.running.delete(uploadId));
      this.running.set(uploadId, p);
    }
    return p;
  }

  /** Test helper: wait for every in-flight finalize. */
  async idle() {
    await Promise.allSettled([...this.running.values()]);
  }

  private async fail(uploadId: string, actor: Actor | null, caseId: string, code: string) {
    await this.db.upload.update({
      where: { id: uploadId },
      data: { state: 'FAILED', failureCode: code },
    });
    await this.audit.record({
      ...(actor ? actorFields(actor) : {}),
      action: 'evidence.upload',
      resourceType: 'Upload',
      resourceId: uploadId,
      caseId,
      result:
        code === 'FORBIDDEN' || code === 'HASH_MISMATCH' || code === 'DEVICE_NOT_TRUSTED'
          ? 'DENY'
          : 'ERROR',
      reason: code,
    });
    await this.quarantine.remove(uploadId).catch(() => undefined);
  }

  private async finalize(uploadId: string) {
    const up = await this.db.upload.findUnique({ where: { id: uploadId } });
    if (!up || up.state !== 'FINALIZING') return;
    const user = await this.db.user.findUnique({
      where: { id: up.userId },
      include: { org: true },
    });
    const actor: Actor | null = user
      ? { userId: user.id, org: user.org.code, roles: user.roles, status: user.status, mfa: true }
      : null;
    try {
      // Membership or status may have changed since the upload started: decide again.
      if (!actor) throw new IngestFailure('FORBIDDEN');
      const { ctx } = await this.access.load(actor, up.caseId);
      if (!this.access.decide(actor, 'evidence.upload', { ...ctx, originOrg: actor.org }).allow)
        throw new IngestFailure('FORBIDDEN');
      // A device revoked since the capture was declared must not get evidence registered (spec §12.1).
      const capture = up.captureId
        ? await this.db.captureRecord.findUnique({
            where: { id: up.captureId },
            include: { device: true },
          })
        : null;
      if (up.captureId && capture?.device.status !== 'ACTIVE')
        throw new IngestFailure('DEVICE_NOT_TRUSTED');
      const manifest = capture ? (capture.manifest as unknown as CaptureManifest) : null;

      const size = Number(up.declaredSize);
      const plaintext = await this.quarantine.read(uploadId, size);
      const h = createHash('sha256');
      let seen = 0;
      const heads: Buffer[] = [];
      for await (const chunk of plaintext()) {
        h.update(chunk);
        if (seen < SNIFF_BYTES) heads.push(Buffer.from(chunk).subarray(0, SNIFF_BYTES - seen));
        seen += chunk.length;
      }
      const detectedMimeType = detectType(Buffer.concat(heads));
      if (seen !== size) throw new IngestFailure('SIZE_MISMATCH');
      if (h.digest('hex') !== up.declaredSha256) throw new IngestFailure('HASH_MISMATCH');
      // Malware scan of the verified bytes (step 6). It only reads: a detection flags the item and blocks
      // downloads until a supervisor decides; the evidence is still registered unchanged. A scanner that is down
      // gives NOT_SCANNED, never clean.
      const scan = await this.scanner.scan(plaintext);

      const sealed = await this.vault.seal({
        caseId: up.caseId,
        plaintext,
        plainSha256: up.declaredSha256,
        plainSize: size,
        stagingFile: this.quarantine.stagingPath(uploadId),
      });

      // RFC 3161 timestamp over the content hash (spec §10.4 step 4). A TSA outage must not lose evidence:
      // the item is registered without a token and flagged (R-TS-TRUST).
      let stamp: TsaStamp | null = null;
      try {
        stamp = await this.tsa.stamp(up.declaredSha256);
      } catch (e) {
        this.log.warn(`TSA failed for upload ${uploadId}: ${(e as Error).message}`);
      }
      const loc = manifest && manifest.location.source !== 'NONE' ? manifest.location : null;
      const missing = manifest
        ? [...new Set([...manifest.missingFields, ...(loc ? [] : ['location'])])]
        : ['capturedAt', 'location'];
      if (!stamp) missing.push('tsaToken');
      const now = new Date();
      const evidenceId = uuidv7();
      const caseRow = await this.db.case.findUniqueOrThrow({
        where: { id: up.caseId },
        select: { code: true },
      });
      await this.db.$transaction(async (tx) => {
        const code = await nextCode(tx, 'EV', now);
        await tx.evidence.create({
          data: {
            id: evidenceId,
            code,
            caseId: up.caseId,
            kind: 'ORIGINAL',
            mediaType: mediaTypeOf(up.mimeType),
            mimeType: up.mimeType,
            sizeBytes: up.declaredSize,
            sha256: up.declaredSha256,
            originalFilename: up.filename,
            title: up.title,
            description: up.description,
            sensitivity: up.sensitivity,
            status: 'RECEIVED',
            integrity: 'VERIFIED',
            lastVerifiedAt: now,
            currentHolderUserId: actor.userId,
            currentHolderOrg: actor.org,
            source: capture ? 'DEVICE_SIGNED' : 'WEB_UPLOAD',
            captureId: capture?.id ?? null,
            deviceId: capture?.deviceId ?? null,
            uploadedById: actor.userId,
            createdAt: now,
          },
        });
        await tx.evidenceMetadata.create({
          data: {
            evidenceId,
            receivedAt: now,
            // A web upload carries no trustworthy capture time or place; EXIF extraction comes with P2.3.
            // A signed capture's time and place are device claims, kept with their source (spec §8.3).
            capturedAt: manifest ? new Date(manifest.capturedAt.value) : null,
            capturedAtSource: manifest ? 'DEVICE' : null,
            deviceClockOffsetSec: manifest?.deviceClockOffsetSec ?? null,
            lat: loc?.lat ?? null,
            lon: loc?.lon ?? null,
            accuracyM: loc?.accuracyM ?? null,
            locationSource: loc?.source ?? 'NONE',
            userNotes: manifest?.notes ?? null,
            missingFields: missing,
            detectedMimeType,
          },
        });
        for (const o of sealed.objects)
          await tx.storageObject.create({
            data: {
              id: o.id,
              evidenceId,
              backend: o.backend,
              locator: o.locator,
              ciphertextSha256: sealed.ciphertextSha256,
              ciphertextSize: BigInt(sealed.ciphertextSize),
              dekWrapped: sealed.dekWrapped,
              kekId: sealed.kekId,
              kekVersion: sealed.kekVersion,
              isPrimary: o.isPrimary,
              state: 'HEALTHY',
              lastVerifiedAt: now,
            },
          });
        for (const c of sealed.checks)
          await tx.integrityCheck.create({
            data: {
              id: uuidv7(),
              evidenceId,
              storageObjectId: c.storageObjectId,
              trigger: 'INGEST',
              result: c.result,
              computedSha256: c.computedSha256,
              scope: c.scope,
              detail: c.detail,
              durationMs: c.durationMs,
              actorUserId: actor.userId,
            },
          });
        if (stamp)
          await tx.tsaToken.create({
            data: {
              id: uuidv7(),
              evidenceId,
              tsaName: stamp.tsaName,
              tokenDer: new Uint8Array(stamp.tokenDer),
              tokenSha256: stamp.tokenSha256,
              genTime: stamp.genTime,
              hashAlgo: stamp.hashAlgo,
              verified: stamp.verified,
            },
          });
        await tx.malwareScan.create({
          data: {
            id: uuidv7(),
            evidenceId,
            result: scan.result,
            engine: scan.engine,
            signature: scan.result === 'DETECTED' ? scan.signature : null,
            reason: scan.result === 'NOT_SCANNED' ? scan.reason : null,
            trigger: 'INGEST',
            actorUserId: actor.userId,
            scannedAt: now,
          },
        });
        if (capture)
          await tx.captureRecord.update({ where: { id: capture.id }, data: { evidenceId } });
        await tx.upload.update({
          where: { id: uploadId },
          data: { state: 'DONE', evidenceId, offset: up.declaredSize },
        });
        await this.ledger.enqueue(tx, {
          org: actor.org,
          fn: 'RegisterEvidence',
          evidenceId,
          createdById: actor.userId,
          payload: {
            actor: { userId: actor.userId, role: actor.roles[0] },
            id: evidenceId,
            code,
            caseCode: caseRow.code,
            sha256: up.declaredSha256,
            ciphertextSha256: sealed.ciphertextSha256,
            locators: sealed.objects.map((o) => o.locator),
            mediaType: mediaTypeOf(up.mimeType),
            mimeType: up.mimeType,
            sizeBytes: size,
            source: capture ? 'DEVICE_SIGNED' : 'WEB_UPLOAD',
            ...(capture
              ? { deviceId: capture.deviceId, manifestSha256: capture.manifestSha256 }
              : {}),
            ...(stamp ? { tsaTokenSha256: stamp.tokenSha256 } : {}),
          },
        });
        const common = { ...actorFields(actor), caseId: up.caseId, result: 'ALLOW' as const };
        await this.audit.record(
          {
            ...common,
            action: 'KEY_RELEASE',
            resourceType: 'Evidence',
            resourceId: evidenceId,
            reason: 'INGEST_SEAL',
          },
          tx,
        );
        await this.audit.record(
          {
            ...common,
            action: 'evidence.upload',
            resourceType: 'Evidence',
            resourceId: evidenceId,
          },
          tx,
        );
      });
      await this.quarantine.remove(uploadId);
      void this.ledger.drain();
      if (scan.result === 'DETECTED')
        await this.alerts
          .raise({
            severity: 'HIGH',
            kind: 'MALWARE_DETECTED',
            message: `Malware scanner flagged an upload; downloads blocked until a supervisor reviews it.`,
            dedupeKey: `malware:${evidenceId}`,
            caseId: up.caseId,
            evidenceId,
            notifyCaseLead: true,
          })
          .catch((e: unknown) =>
            this.log.warn(`malware alert not raised: ${(e as Error).message}`),
          );
      // Content intelligence (P2.3): runs off the request path; a queue failure never affects the evidence.
      // A flagged item is not handed to the analysis tools.
      if (this.analysis.enabled && scan.result !== 'DETECTED')
        await this.analysis
          .enqueue({ id: evidenceId, caseId: up.caseId }, actor.userId)
          .catch((e: unknown) => this.log.warn(`analysis not queued: ${(e as Error).message}`));
    } catch (e) {
      const code =
        e instanceof IngestFailure
          ? e.code
          : e instanceof QuarantineKeyLost
            ? 'EXPIRED'
            : e instanceof StoreUnavailable
              ? 'STORAGE_UNAVAILABLE'
              : e instanceof ReadBackFailed
                ? 'READBACK_FAILED'
                : 'INTERNAL';
      if (code === 'INTERNAL' || code === 'STORAGE_UNAVAILABLE' || code === 'READBACK_FAILED')
        this.log.error(
          `upload ${uploadId} failed: ${code} (${(e as Error).name}: ${(e as Error).message})`,
        );
      await this.fail(uploadId, actor, up.caseId, code);
    }
  }
}
