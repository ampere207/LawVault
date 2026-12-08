import { AnchorService } from '../anchoring/anchor.service';
import { Injectable, Logger } from '@nestjs/common';
import canonicalize from 'canonicalize';
import { createHash } from 'node:crypto';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import type { z } from 'zod';
import { config } from '../../common/config';
import { Problem, problems } from '../../common/problem';
import type {
  CreateDossierRequest,
  DossierManifestSchema,
  DossierSchema,
} from '../../contracts/dossier';
import type { Anchor, Dossier, Prisma } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { TsaPort } from '../capture/tsa';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';
import { personRef } from '../cases/cases.service';
import { nextCode } from '../cases/codes';
import { ComplianceService } from '../legal/compliance.service';
import { sec63Template, type FieldValues } from '../legal/sec63/template';
import { LedgerService } from '../ledger/ledger.service';
import { LedgerPort } from '../ledger/ports';
import { EvidenceVault, type SealResult } from '../storage/evidence-vault.service';
import { KeyService, StoreUnavailable } from '../storage/ports';
import { QrService } from '../verification/qr.service';
import { buildModel, GENERATOR } from './model';
import { DocRenderer, DossierSigner } from './ports';

type Manifest = z.infer<typeof DossierManifestSchema>;
type StoredPdf = Pick<SealResult, 'ciphertextSha256' | 'dekWrapped' | 'kekId' | 'kekVersion'> & {
  objects: SealResult['objects'];
};

const sha256 = (b: Buffer | string) => createHash('sha256').update(b).digest('hex');
const jcs = (v: unknown) => Buffer.from(canonicalize(v) ?? '', 'utf8');

const invalidToken = () =>
  new Problem(
    404,
    'TOKEN_INVALID',
    'Not a valid LawVault code',
    'This code is not genuine or no longer refers to a record.',
  );

/**
 * Case dossier (P3.5, spec §15): model → Typst PDF (PAdES, demo CA) → encrypted storage → signed manifest →
 * RegisterDossier through the ledger outbox. A dossier is never regenerated in place; each run is a new one.
 */
@Injectable()
export class DossierService {
  private readonly log = new Logger(DossierService.name);

  constructor(
    private readonly db: PrismaService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly compliance: ComplianceService,
    private readonly renderer: DocRenderer,
    private readonly signer: DossierSigner,
    private readonly vault: EvidenceVault,
    private readonly keys: KeyService,
    private readonly ledgerOutbox: LedgerService,
    private readonly ledger: LedgerPort,
    private readonly qr: QrService,
    private readonly tsa: TsaPort,
    private readonly anchors: AnchorService,
  ) {}

  verifyUrl(d: Pick<Dossier, 'id' | 'contentSha256'>) {
    return `${config().VERIFY_BASE_URL.replace(/\/$/, '')}/v/${this.qr.issue('dos', d.id, d.contentSha256)}`;
  }

  async generate(
    actor: Actor,
    caseId: string,
    body: z.infer<typeof CreateDossierRequest>,
    meta: Meta,
  ) {
    const { case: c } = await this.access.authorize(actor, 'dossier.generate', caseId, meta);
    const evs = await this.db.evidence.findMany({
      where: {
        caseId,
        shreddedAt: null,
        ...(body.evidenceIds ? { id: { in: body.evidenceIds } } : {}),
      },
      include: { metadata: true },
      orderBy: { createdAt: 'asc' },
    });
    if (body.evidenceIds && evs.length !== new Set(body.evidenceIds).size)
      throw problems.validation('Some evidenceIds are not open items of this case');
    if (evs.length === 0)
      throw new Problem(
        422,
        'NO_EVIDENCE',
        'Nothing to include',
        'A dossier needs at least one evidence item.',
      );
    const ids = evs.map((e) => e.id);
    // Public anchors that already cover these items' registration events (spec §15.2 item 10).
    const anchored = await this.anchors.summaries(ids);
    const anchorRows = [...new Map([...anchored.values()].map((a) => [a.batchId, a])).values()]
      .sort((a, b) => a.batchId - b.batchId)
      .map((a) => ({
        batchId: String(a.batchId),
        network:
          a.network === 'POLYGON_AMOY'
            ? 'Polygon Amoy (testnet)'
            : 'OpenTimestamps (calendar receipt)',
        root: a.merkleRoot,
        tx: a.txHash ?? 'calendar receipt, Bitcoin attestation pending',
        explorer: this.anchors.explorerUrl(a) ?? '',
      }));

    const [custody, links, correlations, anomalies, certs, compliance, me] = await Promise.all([
      this.db.custodyEvent.findMany({ where: { evidenceId: { in: ids } } }),
      this.db.derivativeLink.findMany({ where: { evidenceId: { in: ids } } }),
      this.db.correlationSuggestion.findMany({
        where: { caseId, status: { in: ['SUGGESTED', 'CONFIRMED'] } },
        orderBy: { createdAt: 'asc' },
      }),
      this.db.anomaly.findMany({
        where: { evidenceId: { in: ids } },
        orderBy: { createdAt: 'asc' },
      }),
      this.db.sec63Certificate.findMany({
        where: { evidenceId: { in: ids } },
        orderBy: [{ evidenceId: 'asc' }, { part: 'asc' }, { version: 'desc' }],
      }),
      this.compliance.evaluateCase(caseId),
      this.db.user.findUniqueOrThrow({ where: { id: actor.userId }, include: { org: true } }),
    ]);
    const runs = links.length
      ? await this.db.analysisRun.findMany({ where: { jobId: { in: links.map((l) => l.jobId) } } })
      : [];
    const userIds = [
      ...new Set([
        ...custody.map((x) => x.actorUserId),
        ...evs.flatMap((e) => (e.currentHolderUserId ? [e.currentHolderUserId] : [])),
        ...correlations.flatMap((x) => (x.reviewedById ? [x.reviewedById] : [])),
      ]),
    ];
    const users = new Map(
      (await this.db.user.findMany({ where: { id: { in: userIds } } })).map((u) => [u.id, u.name]),
    );
    const latestCert = new Map<string, (typeof certs)[number]>();
    for (const x of certs)
      if (!latestCert.has(`${x.evidenceId}:${x.part}`))
        latestCert.set(`${x.evidenceId}:${x.part}`, x);

    const id = uuidv7();
    const code = await this.db.$transaction((tx) => nextCode(tx, 'DOS'));
    const generatedAt = new Date();
    const model = buildModel({
      dossier: {
        id,
        code,
        generatedAt,
        scopeNote: body.evidenceIds
          ? 'Selected items (compliance covers the whole case)'
          : 'Whole case',
      },
      generatedBy: { name: me.name, org: me.org.code, role: actor.roles[0] ?? 'UNKNOWN' },
      case: c,
      compliance: compliance,
      evidence: evs.map((e) => ({
        id: e.id,
        code: e.code,
        title: e.title,
        originalFilename: e.originalFilename,
        mediaType: e.mediaType,
        kind: e.kind,
        source: e.source,
        sizeBytes: e.sizeBytes,
        sha256: e.sha256,
        parentId: e.parentId,
        integrity: e.integrity,
        registeredTxId: e.registeredTxId,
        holderOrg: e.currentHolderOrg,
        holderName: e.currentHolderUserId ? (users.get(e.currentHolderUserId) ?? null) : null,
        capturedAt: e.metadata?.capturedAt ?? null,
        capturedAtSource: e.metadata?.capturedAtSource ?? null,
        capturedAtUncertaintySec: e.metadata?.capturedAtUncertaintySec ?? null,
        lat: e.metadata?.lat ?? null,
        lon: e.metadata?.lon ?? null,
        accuracyM: e.metadata?.accuracyM ?? null,
        locationSource: e.metadata?.locationSource ?? null,
      })),
      custody: custody.map((x) => ({
        evidenceId: x.evidenceId,
        seq: x.seq,
        type: x.type,
        actorOrg: x.actorOrg,
        actorName: users.get(x.actorUserId) ?? 'unknown user',
        actorRole: x.actorRole,
        fromOrg: x.fromOrg,
        toOrg: x.toOrg,
        reason: x.reason,
        result: (x.details as { result?: string } | null)?.result ?? null,
        ledgerTxId: x.ledgerTxId,
        blockNumber: x.blockNumber,
        occurredAt: x.occurredAt,
      })),
      lineage: links.map((l) => {
        const run = runs.find((r) => r.jobId === l.jobId && r.pipeline === l.pipeline);
        return {
          evidenceId: l.evidenceId,
          parentId: l.parentId,
          pipeline: l.pipeline,
          tool: run?.tool ?? null,
          toolVersion: run?.toolVersion ?? null,
          model: run?.modelName ? `${run.modelName} ${run.modelVersion ?? ''}`.trim() : null,
          configSha256: run?.configSha256 ?? null,
        };
      }),
      correlations: correlations.map((x) => ({
        aId: x.aId,
        bId: x.bId,
        relation: x.relation,
        status: x.status,
        confidence: x.confidence,
        engine: x.engine,
        modelVersion: x.modelVersion,
        reviewedBy: x.reviewedById ? (users.get(x.reviewedById) ?? null) : null,
        reviewNote: x.reviewNote,
      })),
      anomalies: anomalies.flatMap((a) =>
        a.evidenceId
          ? [
              {
                evidenceId: a.evidenceId,
                kind: a.kind,
                rule: a.rule,
                status: a.status,
                score: a.score,
                summary: a.summary,
                engine: a.engine,
                modelVersion: a.modelVersion,
                limitations: a.limitations,
              },
            ]
          : [],
      ),
      certificates: [...latestCert.values()].map((x) => ({
        evidenceId: x.evidenceId,
        part: x.part,
        version: x.version,
        status: x.status,
        templateVersion: x.templateVersion,
        contentSha256: x.contentSha256,
        fields: x.fields as FieldValues,
      })),
      sec63: sec63Template(),
      anchors: anchorRows,
    });

    // contentSha256 covers the model before the verify link, its own value and the TSA stamp are filled in.
    const contentSha256 = sha256(jcs(model));
    const verifyUrl = this.verifyUrl({ id, contentSha256 });
    let stamp: Awaited<ReturnType<TsaPort['stamp']>> = null;
    try {
      stamp = await this.tsa.stamp(contentSha256);
    } catch (e) {
      // A dossier without a trusted time is still useful; the PDF says it has none.
      this.log.warn(`dossier TSA stamp failed (${(e as Error).name})`);
    }
    model.dossier.contentSha256 = contentSha256;
    model.dossier.verifyUrl = verifyUrl;
    model.tsa = stamp ? { name: stamp.tsaName, genTime: stamp.genTime.toISOString() } : null;

    const rendered = await this.renderer.render(model, verifyUrl);
    const pdfSha256 = sha256(rendered.pdf);
    const stored = await this.store(caseId, rendered.pdf, pdfSha256);

    const warnings = compliance.results
      .filter((r) => r.status === 'FLAG')
      .map((r) => ({
        rule: r.ruleId,
        severity: r.severity,
        evidenceIds: [...new Set(r.findings.flatMap((f) => f.evidenceIds))].filter((x) =>
          ids.includes(x),
        ),
      }));
    const lastSeq = new Map<string, { n: number; max: number }>();
    for (const x of custody) {
      const cur = lastSeq.get(x.evidenceId) ?? { n: 0, max: 0 };
      lastSeq.set(x.evidenceId, { n: cur.n + 1, max: Math.max(cur.max, x.seq) });
    }
    const manifest: Manifest = {
      format: 'lawvault-dossier-manifest/1',
      dossierId: id,
      code,
      caseCode: c.code,
      generatedAt: model.dossier.generatedAt,
      generator: GENERATOR,
      ruleSet: compliance.ruleSet,
      contentSha256,
      pdfSha256,
      signerCertSha256: rendered.signerCertSha256,
      tsa: stamp
        ? {
            name: stamp.tsaName,
            genTime: stamp.genTime.toISOString(),
            tokenSha256: stamp.tokenSha256,
          }
        : null,
      items: evs.map((e) => ({
        evidenceId: e.id,
        code: e.code,
        sha256: e.sha256,
        ledgerTx: e.registeredTxId,
        custodyEvents: lastSeq.get(e.id)?.n ?? 0,
        lastCustodySeq: lastSeq.get(e.id)?.max ?? 0,
        anchor: manifestAnchor(anchored.get(e.id)),
      })),
      warnings,
    };
    const manifestBytes = jcs(manifest);
    const manifestSha256 = sha256(manifestBytes);
    const sig = await this.signer.sign(manifestBytes);

    const outboxId = await this.db.$transaction(async (tx) => {
      const ob = await this.ledgerOutbox.enqueue(tx, {
        org: actor.org,
        fn: 'RegisterDossier',
        payload: {
          id,
          caseCode: c.code,
          pdfSha256,
          manifestSha256,
          evidenceIds: ids,
          generatorVersion: GENERATOR,
        },
        createdById: actor.userId,
      });
      await tx.dossier.create({
        data: {
          id,
          code,
          caseId,
          evidenceIds: ids,
          ruleSet: compliance.ruleSet,
          generator: GENERATOR,
          contentSha256,
          pdfSha256,
          pdfSize: rendered.pdf.length,
          manifest: manifest as unknown as Prisma.InputJsonValue,
          manifestSha256,
          signature: sig.signature,
          keyId: sig.kid,
          signerCertSha256: rendered.signerCertSha256,
          blockers: compliance.summary.blockers,
          warnings: compliance.summary.warnings,
          storage: stored as unknown as Prisma.InputJsonValue,
          tsaName: stamp?.tsaName ?? null,
          tsaGenTime: stamp?.genTime ?? null,
          tsaToken: stamp ? new Uint8Array(stamp.tokenDer) : null,
          outboxId: ob,
          createdById: actor.userId,
          createdAt: generatedAt,
        },
      });
      return ob;
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'dossier.generate',
      resourceType: 'Dossier',
      resourceId: id,
      caseId,
      result: 'ALLOW',
      reason: `${code} items:${ids.length} pdf:${pdfSha256} manifest:${manifestSha256}`,
      ...meta,
    });
    await this.ledgerOutbox.settle(outboxId);
    return this.view(await this.db.dossier.findUniqueOrThrow({ where: { id } }));
  }

  private async store(caseId: string, pdf: Buffer, pdfSha256: string): Promise<StoredPdf> {
    const dir = await mkdtemp(join(tmpdir(), 'lv-dossier-'));
    try {
      const r = await this.vault.seal({
        caseId,
        plaintext: async function* () {
          yield pdf;
        },
        plainSha256: pdfSha256,
        plainSize: pdf.length,
        stagingFile: join(dir, 'dossier.lvenc'),
      });
      return {
        objects: r.objects,
        ciphertextSha256: r.ciphertextSha256,
        dekWrapped: r.dekWrapped,
        kekId: r.kekId,
        kekVersion: r.kekVersion,
      };
    } catch (e) {
      this.log.warn(`dossier storage failed (${(e as Error).name})`);
      throw new Problem(
        503,
        'STORAGE_UNAVAILABLE',
        'Storage unavailable',
        'The dossier could not be stored and verified. Nothing was registered; try again later.',
      );
    } finally {
      await rm(dir, { recursive: true, force: true });
    }
  }

  private async load(actor: Actor, id: string, meta: Meta) {
    const d = await this.db.dossier.findUnique({ where: { id } });
    if (!d) throw problems.notFound('Dossier');
    await this.access.authorize(actor, 'dossier.view', d.caseId, meta);
    return d;
  }

  async list(actor: Actor, caseId: string, meta: Meta) {
    await this.access.authorize(actor, 'dossier.view', caseId, meta);
    const rows = await this.db.dossier.findMany({
      where: { caseId },
      orderBy: { createdAt: 'desc' },
    });
    const items = [];
    for (const d of rows) items.push(await this.view(d));
    return { items };
  }

  async get(actor: Actor, id: string, meta: Meta) {
    return this.view(await this.load(actor, id, meta));
  }

  async manifestFile(actor: Actor, id: string, meta: Meta) {
    const d = await this.load(actor, id, meta);
    await this.audit.record({
      ...actorFields(actor),
      action: 'dossier.downloadManifest',
      resourceType: 'Dossier',
      resourceId: d.id,
      caseId: d.caseId,
      result: 'ALLOW',
      ...meta,
    });
    return {
      manifest: d.manifest as unknown as Manifest,
      signature: { alg: 'Ed25519' as const, kid: d.keyId, value: d.signature },
    };
  }

  /** Verify-then-serve, as for evidence content: the PDF is released only after a stored copy matches pdfSha256. */
  async pdf(actor: Actor, id: string, meta: Meta) {
    const d = await this.load(actor, id, meta);
    const s = d.storage as unknown as StoredPdf;
    const target = { resourceType: 'Dossier', resourceId: d.id, caseId: d.caseId };
    await this.audit.record({
      ...actorFields(actor),
      action: 'KEY_RELEASE',
      ...target,
      result: 'ALLOW',
      reason: 'VIEW_DOSSIER',
      ...meta,
    });
    let dek: Buffer;
    try {
      dek = await this.keys.unwrap(d.caseId, s.dekWrapped);
    } catch (e) {
      if (e instanceof StoreUnavailable) throw e;
      throw new Problem(503, 'STORAGE_UNAVAILABLE', 'Key service unavailable');
    }
    const opened = await this.vault.openVerified(
      {
        caseId: d.caseId,
        sha256: d.pdfSha256,
        storage: s.objects.map((o) => ({
          ...o,
          ciphertextSha256: s.ciphertextSha256,
          dekWrapped: s.dekWrapped,
        })),
      },
      dek,
    );
    const failed = opened.checks.some((x) => x.result === 'FAIL');
    if (!opened.stream || !opened.served) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'dossier.downloadPdf',
        ...target,
        result: 'ERROR',
        reason: failed ? 'MISMATCH' : 'UNAVAILABLE',
        ...meta,
      });
      throw failed
        ? new Problem(
            409,
            'INTEGRITY_MISMATCH',
            'Integrity check failed',
            'No stored copy of this dossier matches its registered hash.',
          )
        : new Problem(503, 'STORAGE_UNAVAILABLE', 'Dossier storage unavailable');
    }
    await this.audit.record({
      ...actorFields(actor),
      action: 'dossier.downloadPdf',
      ...target,
      result: 'ALLOW',
      reason: `SERVED_FROM_${opened.served.backend}`,
      ...meta,
    });
    return { stream: opened.stream, size: d.pdfSize, sha256: d.pdfSha256, code: d.code };
  }

  /** Public: registered hashes only, re-checked against the ledger record (spec §15.4). */
  async verifyPublic(token: string) {
    const p = this.qr.check(token);
    if (!p || p.t !== 'dos') throw invalidToken();
    const d = await this.db.dossier.findUnique({ where: { id: p.id } });
    if (!d || !d.contentSha256.startsWith(p.h)) throw invalidToken();
    let ledger: {
      state: 'CONFIRMED' | 'DIFFERS' | 'UNAVAILABLE' | 'NOT_REGISTERED';
      txId: string | null;
    } = { state: 'NOT_REGISTERED', txId: null };
    if (d.registeredTxId) {
      try {
        const rec = JSON.parse(await this.ledger.evaluate('POLICE', 'GetDossier', d.id)) as {
          pdfSha256?: string;
          manifestSha256?: string;
        };
        ledger = {
          state:
            rec.pdfSha256 === d.pdfSha256 && rec.manifestSha256 === d.manifestSha256
              ? 'CONFIRMED'
              : 'DIFFERS',
          txId: d.registeredTxId,
        };
      } catch (e) {
        this.log.warn(`public dossier verify: ledger read failed (${(e as Error).name})`);
        ledger = { state: 'UNAVAILABLE', txId: d.registeredTxId };
      }
    }
    return {
      kind: 'DOSSIER' as const,
      code: d.code,
      generatedAt: d.createdAt.toISOString(),
      evidenceCount: d.evidenceIds.length,
      pdfSha256: d.pdfSha256,
      manifestSha256: d.manifestSha256,
      keyId: d.keyId,
      signerCertSha256: d.signerCertSha256,
      blockers: d.blockers,
      warnings: d.warnings,
      ledger,
      anchor: await this.anchors.proofForDossier(d.id),
    };
  }

  private async view(d: Dossier): Promise<z.infer<typeof DossierSchema>> {
    const by = await this.db.user.findUnique({
      where: { id: d.createdById },
      include: { org: true },
    });
    return {
      id: d.id,
      code: d.code,
      caseId: d.caseId,
      status: d.status,
      evidenceCount: d.evidenceIds.length,
      ruleSet: d.ruleSet,
      generator: d.generator,
      contentSha256: d.contentSha256,
      pdfSha256: d.pdfSha256,
      pdfSize: d.pdfSize,
      manifestSha256: d.manifestSha256,
      keyId: d.keyId,
      signerCertSha256: d.signerCertSha256,
      blockers: d.blockers,
      warnings: d.warnings,
      tsa:
        d.tsaName && d.tsaGenTime ? { name: d.tsaName, genTime: d.tsaGenTime.toISOString() } : null,
      registeredTxId: d.registeredTxId,
      registeredAt: d.registeredAt?.toISOString() ?? null,
      createdBy: by ? personRef(by) : null,
      createdAt: d.createdAt.toISOString(),
      verifyUrl: this.verifyUrl(d),
    };
  }
}

/** Manifest form of an anchor (spec §15.2 example). */
function manifestAnchor(a: Anchor | undefined) {
  if (!a) return null;
  return {
    batchId: a.batchId,
    root: `0x${a.merkleRoot}`,
    network: a.network === 'POLYGON_AMOY' ? ('polygon-amoy' as const) : ('opentimestamps' as const),
    tx: a.txHash,
  };
}
