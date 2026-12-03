import { createHash, createHmac, timingSafeEqual } from 'node:crypto';
import { rm } from 'node:fs/promises';
import { join } from 'node:path';
import { Injectable } from '@nestjs/common';
import canonicalize from 'canonicalize';
import type { z } from 'zod';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import type {
  InternalDerivativeQuery,
  InternalFinishBody,
  InternalRunBody,
} from '../../contracts/analysis';
import { Prisma } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, type Meta } from '../cases/case-access.service';
import { AnalysisQueue } from '../evidence/analysis-queue';
import { EvidenceService, integrityFrom } from '../evidence/evidence.service';
import { mediaTypeOf } from '../evidence/ingest.service';
import { LedgerService } from '../ledger/ledger.service';
import { EvidenceVault } from '../storage/evidence-vault.service';
import { KeyService } from '../storage/ports';

const MAX_DERIVATIVE_BYTES = 50 * 1024 * 1024;
const LEDGER_ROLES = [
  'FIELD_OFFICER',
  'INVESTIGATOR',
  'FORENSIC_ANALYST',
  'SUPERVISOR',
  'LEGAL_REVIEWER',
];

const iso = (d: Date) => d.toISOString();
const isoOrNull = (d: Date | null) => (d ? d.toISOString() : null);
const sha256Hex = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');

/**
 * Content intelligence on the API side (spec §13.1–13.3): serves verified plaintext to the AI worker through
 * signed, short-lived links; stores derivatives as encrypted evidence (kind DERIVATIVE, on the ledger with their
 * parent); records provenance runs and extracted content. The original is never modified.
 */
@Injectable()
export class AnalysisService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly evidence: EvidenceService,
    private readonly queue: AnalysisQueue,
    private readonly ledger: LedgerService,
    private readonly vault: EvidenceVault,
    private readonly keys: KeyService,
  ) {}

  // ---- worker side --------------------------------------------------------------------------------------------

  private sign(jobId: string, evidenceId: string, exp: number) {
    return createHmac('sha256', config().AI_SERVICE_TOKEN ?? '')
      .update(`${jobId}.${evidenceId}.${exp}`)
      .digest('hex');
  }

  private async job(jobId: string) {
    const job = await this.db.analysisJob.findUnique({ where: { id: jobId } });
    if (!job) throw problems.notFound('Analysis job');
    return job;
  }

  async start(jobId: string) {
    const job = await this.job(jobId);
    if (job.status === 'SUCCEEDED' || job.status === 'SKIPPED_UNSUPPORTED')
      throw problems.conflict('JOB_FINISHED', `Job is ${job.status.toLowerCase()}.`);
    const updated = await this.db.analysisJob.update({
      where: { id: jobId },
      data: { status: 'RUNNING', attempts: { increment: 1 }, startedAt: new Date(), error: null },
    });
    const ev = await this.db.evidence.findUniqueOrThrow({
      where: { id: job.evidenceId },
      include: { metadata: true },
    });
    const m = ev.metadata;
    const exp = Math.floor(Date.now() / 1000) + config().AI_CONTENT_LINK_TTL_SEC;
    return {
      job: { id: job.id, pipeline: job.pipeline, attempts: updated.attempts },
      evidence: {
        id: ev.id,
        code: ev.code,
        caseId: ev.caseId,
        sha256: ev.sha256,
        sizeBytes: Number(ev.sizeBytes),
        mimeType: ev.mimeType,
        mediaType: ev.mediaType,
        originalFilename: ev.originalFilename,
        // Claims the tamper screening compares with embedded metadata (spec §13.6).
        capturedAt: m?.capturedAt?.toISOString() ?? null,
        capturedAtSource: m?.capturedAtSource ?? null,
        receivedAt: (m?.receivedAt ?? ev.createdAt).toISOString(),
        lat: m?.lat ?? null,
        lon: m?.lon ?? null,
        accuracyM: m?.accuracyM ?? null,
        locationSource: m?.locationSource ?? null,
      },
      contentPath: `/internal/analysis/jobs/${job.id}/content?exp=${exp}&sig=${this.sign(job.id, ev.id, exp)}`,
    };
  }

  /** Verify-then-stream for the worker; the link is bound to one job and evidence item and expires. */
  async content(jobId: string, exp: number, sig: string) {
    const job = await this.job(jobId);
    const want = Buffer.from(this.sign(job.id, job.evidenceId, exp), 'hex');
    const got = Buffer.from(/^[0-9a-f]{64}$/.test(sig) ? sig : '', 'hex');
    if (got.length !== want.length || !timingSafeEqual(got, want) || exp < Date.now() / 1000)
      throw new Problem(403, 'LINK_INVALID', 'Content link invalid or expired');
    const ev = await this.db.evidence.findUniqueOrThrow({
      where: { id: job.evidenceId },
      include: { storage: true },
    });
    if (ev.status === 'DISPOSED') throw new Problem(410, 'DISPOSED', 'Evidence was disposed');
    const so = ev.storage.find((s) => s.isPrimary) ?? ev.storage[0];
    if (!so) throw new Problem(503, 'STORAGE_UNAVAILABLE', 'No stored copy is recorded');
    const target = { resourceType: 'Evidence', resourceId: ev.id, caseId: ev.caseId };
    await this.audit.record({
      action: 'KEY_RELEASE',
      ...target,
      result: 'ALLOW',
      reason: `AI_ANALYSIS:${job.id}`,
    });
    const dek = await this.keys.unwrap(ev.caseId, so.dekWrapped);
    const opened = await this.vault.openVerified(ev, dek);
    for (const c of opened.checks)
      await this.db.integrityCheck.create({
        data: {
          id: uuidv7(),
          evidenceId: ev.id,
          storageObjectId: c.storageObjectId,
          trigger: 'ON_ACCESS',
          result: c.result,
          computedSha256: c.computedSha256,
          scope: c.scope,
          detail: c.detail,
          durationMs: c.durationMs,
        },
      });
    if (!opened.stream) {
      const integrity = integrityFrom(opened.checks);
      throw integrity === 'MISMATCH'
        ? new Problem(409, 'INTEGRITY_MISMATCH', 'Integrity check failed')
        : new Problem(503, 'STORAGE_UNAVAILABLE', 'Evidence storage unavailable');
    }
    return {
      stream: opened.stream,
      size: Number(ev.sizeBytes),
      mimeType: ev.mimeType,
      sha256: ev.sha256,
    };
  }

  /** Store one derivative (idempotent on job + name) and register it on the ledger under its parent. */
  async addDerivative(
    jobId: string,
    q: z.infer<typeof InternalDerivativeQuery>,
    body: AsyncIterable<Uint8Array>,
  ) {
    const job = await this.job(jobId);
    const existing = await this.db.derivativeLink.findUnique({
      where: { jobId_name: { jobId, name: q.name } },
    });
    if (existing) return this.derivativeRef(existing.evidenceId);

    const parts: Buffer[] = [];
    let size = 0;
    for await (const c of body) {
      size += c.length;
      if (size > MAX_DERIVATIVE_BYTES)
        throw new Problem(413, 'UPLOAD_TOO_LARGE', 'Derivative too large');
      parts.push(Buffer.from(c));
    }
    const bytes = Buffer.concat(parts);
    if (sha256Hex(bytes) !== q.sha256)
      throw new Problem(422, 'HASH_MISMATCH', 'Derivative bytes do not match the declared SHA-256');

    const parent = await this.db.evidence.findUniqueOrThrow({
      where: { id: job.evidenceId },
      include: { case: { select: { code: true } } },
    });
    const holderId = parent.currentHolderUserId ?? parent.uploadedById;
    const holder = await this.db.user.findUniqueOrThrow({
      where: { id: holderId },
      select: { roles: true },
    });
    const role = holder.roles.find((r) => LEDGER_ROLES.includes(r)) ?? 'INVESTIGATOR';
    const org = parent.currentHolderOrg ?? 'POLICE';

    const id = uuidv7();
    const staging = join(config().UPLOAD_DIR, `derivative-${id}.lvenc`);
    let sealed;
    try {
      sealed = await this.vault.seal({
        caseId: parent.caseId,
        plaintext: async function* () {
          yield bytes;
        },
        plainSha256: q.sha256,
        plainSize: bytes.length,
        stagingFile: staging,
      });
    } finally {
      await rm(staging, { force: true });
    }
    const now = new Date();
    const mediaType = mediaTypeOf(q.mimeType);
    try {
      await this.db.$transaction(async (tx) => {
        const n = await tx.evidence.count({ where: { parentId: parent.id } });
        const code = `${parent.code}-D${String(n + 1).padStart(2, '0')}`;
        await tx.evidence.create({
          data: {
            id,
            code,
            caseId: parent.caseId,
            parentId: parent.id,
            kind: 'DERIVATIVE',
            mediaType,
            mimeType: q.mimeType,
            sizeBytes: BigInt(bytes.length),
            sha256: q.sha256,
            originalFilename: q.name,
            title: q.label ?? q.name,
            description: `Derived by the ${q.pipeline} pipeline from ${parent.code} (analysis job ${job.id}).`,
            sensitivity: parent.sensitivity,
            status: 'RECEIVED',
            integrity: 'VERIFIED',
            lastVerifiedAt: now,
            currentHolderUserId: parent.currentHolderUserId,
            currentHolderOrg: parent.currentHolderOrg,
            source: 'DERIVED',
            uploadedById: holderId,
            createdAt: now,
          },
        });
        await tx.evidenceMetadata.create({
          data: { evidenceId: id, receivedAt: now, missingFields: ['capturedAt', 'location'] },
        });
        for (const o of sealed.objects)
          await tx.storageObject.create({
            data: {
              id: o.id,
              evidenceId: id,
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
              evidenceId: id,
              storageObjectId: c.storageObjectId,
              trigger: 'INGEST',
              result: c.result,
              computedSha256: c.computedSha256,
              scope: c.scope,
              detail: c.detail,
              durationMs: c.durationMs,
            },
          });
        await tx.derivativeLink.create({
          data: {
            evidenceId: id,
            parentId: parent.id,
            jobId,
            pipeline: q.pipeline,
            name: q.name,
            label: q.label ?? null,
          },
        });
        await this.ledger.enqueue(tx, {
          org,
          fn: 'RegisterEvidence',
          evidenceId: id,
          createdById: holderId,
          payload: {
            actor: { userId: holderId, role },
            id,
            code,
            caseCode: parent.case.code,
            parentId: parent.id,
            sha256: q.sha256,
            ciphertextSha256: sealed.ciphertextSha256,
            locators: sealed.objects.map((o) => o.locator),
            mediaType,
            mimeType: q.mimeType,
            sizeBytes: bytes.length,
            source: 'DERIVED',
          },
        });
        await this.audit.record(
          {
            action: 'evidence.derive',
            resourceType: 'Evidence',
            resourceId: id,
            caseId: parent.caseId,
            result: 'ALLOW',
            reason: `${q.pipeline}:${job.id}`,
          },
          tx,
        );
      });
    } catch (e) {
      // A concurrent retry of the same derivative won the race: return its record.
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        const won = await this.db.derivativeLink.findUnique({
          where: { jobId_name: { jobId, name: q.name } },
        });
        if (won) return this.derivativeRef(won.evidenceId);
      }
      throw e;
    }
    void this.ledger.drain();
    return this.derivativeRef(id);
  }

  private async derivativeRef(id: string) {
    const ev = await this.db.evidence.findUniqueOrThrow({ where: { id } });
    return { id: ev.id, code: ev.code, sha256: ev.sha256 };
  }

  /** One provenance run with its extracted content; idempotent on (job, pipeline). */
  async addRun(jobId: string, r: z.infer<typeof InternalRunBody>) {
    const job = await this.job(jobId);
    const existing = await this.db.analysisRun.findUnique({
      where: { jobId_pipeline: { jobId, pipeline: r.pipeline } },
    });
    if (existing) return { id: existing.id, replay: true };
    const ev = await this.db.evidence.findUniqueOrThrow({ where: { id: job.evidenceId } });
    if (!r.inputSha256.includes(ev.sha256))
      throw new Problem(422, 'PROVENANCE_INVALID', 'Inputs must include the original SHA-256');
    if (sha256Hex(canonicalize(r.config) ?? '') !== r.configSha256)
      throw new Problem(
        422,
        'PROVENANCE_INVALID',
        'configSha256 is not the SHA-256 of the JCS config',
      );
    const links = await this.db.derivativeLink.findMany({ where: { jobId } });
    const byName = new Map(links.map((l) => [l.name, l.evidenceId]));
    const runId = uuidv7();
    await this.db.$transaction(async (tx) => {
      await tx.analysisRun.create({
        data: {
          id: runId,
          jobId,
          pipeline: r.pipeline,
          tool: r.tool,
          toolVersion: r.toolVersion,
          modelName: r.modelName ?? null,
          modelVersion: r.modelVersion ?? null,
          modelWeightsSha256: r.modelWeightsSha256 ?? null,
          config: r.config as Prisma.InputJsonValue,
          configSha256: r.configSha256,
          inputSha256: r.inputSha256,
          outputSha256: r.outputSha256,
          startedAt: new Date(r.startedAt),
          finishedAt: new Date(r.finishedAt),
          host: r.host,
          status: r.status,
          warnings: r.warnings,
          limitations: r.limitations ?? null,
        },
      });
      for (const x of r.extracted) {
        const derivativeId = x.derivativeName ? byName.get(x.derivativeName) : undefined;
        if (x.derivativeName && !derivativeId)
          throw new Problem(422, 'PROVENANCE_INVALID', `Unknown derivative ${x.derivativeName}`);
        await tx.extractedContent.create({
          data: {
            id: uuidv7(),
            evidenceId: ev.id,
            derivativeId: derivativeId ?? null,
            kind: x.kind,
            language: x.language ?? null,
            text: x.text ?? null,
            content:
              x.content === undefined || x.content === null
                ? Prisma.JsonNull
                : (x.content as Prisma.InputJsonValue),
            confidence: x.confidence ?? null,
            analysisRunId: runId,
          },
        });
      }
    });
    return { id: runId, replay: false };
  }

  async finish(jobId: string, b: z.infer<typeof InternalFinishBody>) {
    await this.job(jobId);
    await this.db.analysisJob.update({
      where: { id: jobId },
      data: { status: b.status, error: b.error ?? null, finishedAt: new Date() },
    });
    return { ok: true };
  }

  // ---- user side ----------------------------------------------------------------------------------------------

  async view(actor: Actor, id: string, meta: Meta) {
    // Extracted text and images reveal content: same rule as viewing the content itself.
    const ev = await this.evidence.authorizeContent(actor, id, meta);
    const jobs = await this.db.analysisJob.findMany({
      where: { evidenceId: ev.id },
      orderBy: { createdAt: 'desc' },
      include: { runs: { orderBy: { startedAt: 'asc' } } },
    });
    const extracted = await this.db.extractedContent.findMany({
      where: { evidenceId: ev.id },
      orderBy: { createdAt: 'asc' },
    });
    const links = await this.db.derivativeLink.findMany({
      where: { parentId: ev.id },
      orderBy: { createdAt: 'asc' },
    });
    const derived = await this.db.evidence.findMany({
      where: { id: { in: links.map((l) => l.evidenceId) } },
    });
    const byId = new Map(derived.map((d) => [d.id, d]));
    await this.audit.record({
      ...actorFields(actor),
      action: 'analysis.view',
      resourceType: 'Evidence',
      resourceId: ev.id,
      caseId: ev.caseId,
      result: 'ALLOW',
      ...meta,
    });
    return {
      evidenceId: ev.id,
      originalSha256: ev.sha256,
      jobs: jobs.map((j) => ({
        id: j.id,
        pipeline: j.pipeline,
        status: j.status,
        attempts: j.attempts,
        error: j.error,
        createdAt: iso(j.createdAt),
        startedAt: isoOrNull(j.startedAt),
        finishedAt: isoOrNull(j.finishedAt),
      })),
      runs: jobs.flatMap((j) =>
        j.runs.map((r) => ({
          id: r.id,
          jobId: r.jobId,
          pipeline: r.pipeline,
          tool: r.tool,
          toolVersion: r.toolVersion,
          modelName: r.modelName,
          modelVersion: r.modelVersion,
          modelWeightsSha256: r.modelWeightsSha256,
          configJson: JSON.stringify(r.config),
          configSha256: r.configSha256,
          inputSha256: r.inputSha256,
          outputSha256: r.outputSha256,
          startedAt: iso(r.startedAt),
          finishedAt: iso(r.finishedAt),
          host: r.host,
          status: r.status,
          warnings: r.warnings,
          limitations: r.limitations,
        })),
      ),
      extracted: extracted.map((x) => ({
        id: x.id,
        kind: x.kind,
        runId: x.analysisRunId,
        derivativeId: x.derivativeId,
        derivativeCode: x.derivativeId ? (byId.get(x.derivativeId)?.code ?? null) : null,
        language: x.language,
        text: x.text,
        contentJson: x.content === null ? null : JSON.stringify(x.content),
        confidence: x.confidence,
      })),
      derivatives: links.flatMap((l) => {
        const d = byId.get(l.evidenceId);
        return d
          ? [
              {
                id: d.id,
                code: d.code,
                pipeline: l.pipeline,
                name: l.name,
                label: l.label,
                mimeType: d.mimeType,
                sha256: d.sha256,
                sizeBytes: Number(d.sizeBytes),
                onLedger: !!d.registeredTxId,
              },
            ]
          : [];
      }),
    };
  }

  async rerun(actor: Actor, id: string, meta: Meta) {
    const ev = await this.evidence.authorizeAction(actor, id, 'analysis.run', meta);
    if (ev.kind !== 'ORIGINAL')
      throw problems.conflict('ANALYSIS_UNAVAILABLE', 'Derivatives are not analysed again.');
    if (!this.queue.enabled)
      throw new Problem(503, 'ANALYSIS_UNAVAILABLE', 'Content analysis is not configured');
    const active = await this.db.analysisJob.findFirst({
      where: { evidenceId: ev.id, status: { in: ['QUEUED', 'RUNNING'] } },
    });
    if (active) {
      // Re-publish: a lost stream message must not leave the job stuck.
      await this.queue.publish(active, meta.requestId ?? undefined);
      throw problems.conflict('ANALYSIS_IN_PROGRESS', 'Analysis is already queued or running.');
    }
    const job = await this.queue.enqueue(ev, actor.userId, meta.requestId ?? undefined);
    await this.audit.record({
      ...actorFields(actor),
      action: 'analysis.run',
      resourceType: 'Evidence',
      resourceId: ev.id,
      caseId: ev.caseId,
      result: 'ALLOW',
      ...meta,
    });
    return {
      id: job.id,
      pipeline: job.pipeline,
      status: job.status,
      attempts: job.attempts,
      error: job.error,
      createdAt: iso(job.createdAt),
      startedAt: null,
      finishedAt: null,
    };
  }
}
