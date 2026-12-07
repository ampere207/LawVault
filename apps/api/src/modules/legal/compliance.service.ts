import { Injectable } from '@nestjs/common';
import canonicalize from 'canonicalize';
import { createHash } from 'node:crypto';
import type { z } from 'zod';
import { Problem, problems } from '../../common/problem';
import type { LegalRefSchema, SaveSec63Request } from '../../contracts/compliance';
import { Prisma } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import { can, type Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';
import { personRef } from '../cases/cases.service';
import { EvidenceService } from '../evidence/evidence.service';
import { complianceRules, evaluate, type CaseSnapshot } from './compliance/engine';
import { citationOf } from './legal.service';
import { autofill } from './sec63/autofill';
import {
  invalidValues,
  missingRequired,
  partFields,
  sec63Template,
  type FieldValues,
  type PartKey,
} from './sec63/template';

const splitValues = (v: FieldValues) => ({
  text: Object.fromEntries(
    Object.entries(v).filter((e): e is [string, string] => !Array.isArray(e[1])),
  ),
  ticks: Object.fromEntries(
    Object.entries(v).filter((e): e is [string, string[]] => Array.isArray(e[1])),
  ),
});

export const COMPLIANCE_NOTICE =
  'Procedural flags for review, generated from LawVault records by rules not yet reviewed by counsel. ' +
  'A pass does not mean the case is legally compliant, and a flag is not a finding of misconduct.';
export const SEC63_NOTICE =
  'Auto-filled values come from LawVault records and are suggestions: check every one. LawVault never signs. ' +
  'Marking a part final means the text is ready for the named person to sign on the printed certificate.';

const SEVERITY_ORDER = { BLOCKER: 0, WARN: 1, INFO: 2 } as const;
const STATUS_ORDER = { FLAG: 0, NOT_EVALUATED: 1, PASS: 2 } as const;

/** Procedural compliance checker and BSA s.63 certificates (P3.4, spec §14.4–§14.5). */
@Injectable()
export class ComplianceService {
  constructor(
    private readonly db: PrismaService,
    private readonly audit: AuditService,
    private readonly access: CaseAccess,
    private readonly evidence: EvidenceService,
  ) {}

  async report(actor: Actor, caseId: string, meta: Meta) {
    await this.access.authorize(actor, 'dossier.view', caseId, meta);
    const r = await this.evaluateCase(caseId);
    await this.audit.record({
      ...actorFields(actor),
      action: 'compliance.evaluate',
      resourceType: 'Case',
      resourceId: caseId,
      caseId,
      result: 'ALLOW',
      reason: `${r.ruleSet}: ${r.summary.blockers} blocker(s), ${r.summary.warnings} warning(s)`,
      ...meta,
    });
    return r;
  }

  /** The rule results for a case, unaudited: callers authorize and audit (report, dossier generation). */
  async evaluateCase(caseId: string) {
    const rules = complianceRules();
    const snap = await this.snapshot(caseId);
    const refs = await this.refs(rules.rules.flatMap((r) => (r.legalRef ? [r.legalRef] : [])));
    const results = evaluate(rules, snap)
      .map(({ rule, status, findings }) => {
        const ref = rule.legalRef
          ? refs.get(citationOf(rule.legalRef.act, rule.legalRef.section, rule.legalRef.subsection))
          : null;
        return {
          ruleId: rule.id,
          title: rule.title,
          severity: rule.severity,
          status,
          legalRef: ref ?? null,
          message: rule.message,
          remediation: rule.remediation,
          findings,
          verifiedByCounsel: rule.verifiedByCounsel,
        };
      })
      .sort(
        (a, b) =>
          STATUS_ORDER[a.status] - STATUS_ORDER[b.status] ||
          SEVERITY_ORDER[a.severity] - SEVERITY_ORDER[b.severity],
      );
    const flagged = (sev: string) =>
      results.filter((r) => r.status === 'FLAG' && r.severity === sev).length;
    return {
      caseId,
      ruleSet: rules.ruleSet,
      evaluatedAt: snap.now.toISOString(),
      summary: {
        blockers: flagged('BLOCKER'),
        warnings: flagged('WARN'),
        info: flagged('INFO'),
        notEvaluated: results.filter((r) => r.status === 'NOT_EVALUATED').length,
        passed: results.filter((r) => r.status === 'PASS').length,
      },
      results,
      notice: COMPLIANCE_NOTICE,
    };
  }

  async certificate(actor: Actor, evidenceId: string, part: PartKey, meta: Meta) {
    const { ev, ctx, target } = await this.evidence.load(actor, evidenceId);
    await this.access.enforce(actor, 'evidence.viewMeta', ctx, target, meta);
    return this.view(actor, ev.id, part, can(actor, `sec63.part${part}`, ctx).allow);
  }

  async save(
    actor: Actor,
    evidenceId: string,
    part: PartKey,
    b: z.infer<typeof SaveSec63Request>,
    meta: Meta,
  ) {
    const { ev, ctx, target } = await this.evidence.load(actor, evidenceId);
    await this.access.enforce(actor, `sec63.part${part}`, ctx, target, meta);
    const t = sec63Template();
    const fields: FieldValues = {
      ...Object.fromEntries(Object.entries(b.fields.text).map(([k, v]) => [k, v.trim()])),
      ...b.fields.ticks,
    };
    const both = Object.keys(b.fields.text).filter((k) => k in b.fields.ticks);
    if (both.length) throw problems.validation(`Given as text and as ticks: ${both.join(', ')}`);
    const bad = invalidValues(t, part, fields);
    if (bad.length) throw problems.validation(bad.join('; '), bad);
    if (b.status === 'FINAL') {
      const missing = missingRequired(t, part, fields);
      if (missing.length)
        throw new Problem(
          422,
          'SEC63_INCOMPLETE',
          'Required fields are empty',
          `Fill these before marking Part ${part} final: ${missing.map((k) => t.fields[k]?.label ?? k).join(', ')}.`,
        );
    }
    const latest = await this.db.sec63Certificate.findFirst({
      where: { evidenceId: ev.id, part },
      orderBy: { version: 'desc' },
    });
    if ((latest?.version ?? 0) !== b.baseVersion)
      throw problems.conflict(
        'STALE_VERSION',
        `Part ${part} has changed since you opened it (now version ${latest?.version ?? 0}). Reload and redo your edits.`,
      );
    const version = b.baseVersion + 1;
    const content = {
      evidenceId: ev.id,
      part,
      version,
      templateVersion: t.version,
      fields,
      status: b.status,
    };
    const contentSha256 = createHash('sha256')
      .update(canonicalize(content) ?? '')
      .digest('hex');
    try {
      await this.db.sec63Certificate.create({
        data: {
          id: uuidv7(),
          evidenceId: ev.id,
          caseId: ev.caseId,
          part,
          version,
          templateVersion: t.version,
          fields,
          status: b.status,
          contentSha256,
          authorId: actor.userId,
        },
      });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002')
        throw problems.conflict(
          'STALE_VERSION',
          `Part ${part} was saved by someone else just now. Reload.`,
        );
      throw e;
    }
    // Field values can hold personal details (names, addresses): the audit records only the decision and hash.
    await this.audit.record({
      ...actorFields(actor),
      action: `sec63.part${part}.save`,
      ...target,
      result: 'ALLOW',
      reason: `v${version} ${b.status} sha256:${contentSha256}`,
      ...meta,
    });
    return this.view(actor, ev.id, part, true);
  }

  private async view(actor: Actor, evidenceId: string, part: PartKey, canEdit: boolean) {
    const t = sec63Template();
    const ev = await this.db.evidence.findUniqueOrThrow({
      where: { id: evidenceId },
      include: { metadata: true, custodyEvents: { orderBy: { seq: 'asc' } } },
    });
    const [device, tsa, checks, me, versions] = await Promise.all([
      ev.deviceId ? this.db.device.findUnique({ where: { id: ev.deviceId } }) : null,
      this.db.tsaToken.findUnique({ where: { evidenceId } }),
      this.db.integrityCheck.findMany({
        where: { evidenceId },
        orderBy: { checkedAt: 'desc' },
        take: 3,
      }),
      this.db.user.findUnique({ where: { id: actor.userId } }),
      this.db.sec63Certificate.findMany({
        where: { evidenceId, part },
        orderBy: { version: 'desc' },
      }),
    ]);
    const filled = autofill({
      part,
      evidence: ev,
      device,
      capture: ev.metadata
        ? {
            capturedAt: ev.metadata.capturedAt,
            capturedAtSource: ev.metadata.capturedAtSource,
            uncertaintySec: ev.metadata.capturedAtUncertaintySec,
          }
        : null,
      tsa,
      signerName: me?.name ?? null,
      checks,
      custody: ev.custodyEvents,
    });
    const latest = versions[0];
    const author = latest
      ? await this.db.user.findUnique({ where: { id: latest.authorId }, include: { org: true } })
      : null;
    return {
      evidenceId,
      evidenceCode: ev.code,
      part,
      template: {
        version: t.version,
        reference: t.source.reference,
        sourceKey: t.source.key,
        sourceSha256: t.source.sha256,
        heading: t.heading,
        title: t.parts[part].title,
        filledBy: t.parts[part].filledBy,
        lines: t.parts[part].lines,
      },
      fields: partFields(t, part).map((key) => {
        const f = t.fields[key];
        if (!f) throw new Error(`template field ${key} missing`);
        return {
          key,
          label: f.label,
          type: f.type,
          required: f.required,
          options: f.options ?? null,
          requiredWhen: f.requiredWhen ?? null,
          suggested: (() => {
            const s = filled.values[key];
            if (!s) return null;
            return Array.isArray(s.value)
              ? { text: null, ticks: s.value, source: s.source }
              : { text: s.value, ticks: null, source: s.source };
          })(),
        };
      }),
      context: filled.context,
      latest: latest
        ? {
            version: latest.version,
            status: latest.status,
            templateVersion: latest.templateVersion,
            fields: splitValues(latest.fields as FieldValues),
            contentSha256: latest.contentSha256,
            author: author ? personRef(author) : null,
            createdAt: latest.createdAt.toISOString(),
          }
        : null,
      history: versions.map((v) => ({
        version: v.version,
        status: v.status,
        createdAt: v.createdAt.toISOString(),
      })),
      canEdit,
      notice: SEC63_NOTICE,
    };
  }

  /** Looks each cited section up in the ingested corpus; a missing one is reported, never filled in. */
  private async refs(list: Array<{ act: string; section: string; subsection?: string }>) {
    const out = new Map<string, z.infer<typeof LegalRefSchema>>();
    for (const r of list) {
      const citation = citationOf(r.act, r.section, r.subsection);
      if (out.has(citation)) continue;
      const rows = await this.db.legalSection.findMany({
        where: { act: r.act, section: r.section, current: true },
        select: { title: true, subsection: true, sourceId: true },
      });
      // The cited sub-section if stored as its own row, else the whole section (stored unsplit).
      const row = r.subsection
        ? (rows.find((x) => x.subsection === r.subsection) ??
          rows.find((x) => x.subsection === null))
        : (rows.find((x) => x.subsection === null) ?? rows[0]);
      const source = row
        ? await this.db.legalSource.findUnique({ where: { id: row.sourceId } })
        : null;
      out.set(citation, {
        citation,
        act: r.act,
        section: r.section,
        subsection: r.subsection ?? null,
        title: row?.title ?? null,
        inCorpus: !!row,
        sourceKey: source?.key ?? null,
        versionNote: source?.versionNote ?? null,
      });
    }
    return out;
  }

  private async snapshot(caseId: string): Promise<CaseSnapshot> {
    const evs = await this.db.evidence.findMany({
      where: { caseId, shreddedAt: null },
      include: { metadata: true },
      orderBy: { createdAt: 'asc' },
    });
    const ids = evs.map((e) => e.id);
    const [custody, checks, tsa, certs, tasks, approvals, links] = await Promise.all([
      this.db.custodyEvent.findMany({ where: { evidenceId: { in: ids } } }),
      this.db.integrityCheck.findMany({
        where: { evidenceId: { in: ids } },
        select: { evidenceId: true, result: true, checkedAt: true },
      }),
      this.db.tsaToken.findMany({
        where: { evidenceId: { in: ids } },
        select: { evidenceId: true },
      }),
      this.db.sec63Certificate.findMany({
        where: { caseId },
        orderBy: { version: 'desc' },
        select: { evidenceId: true, part: true, status: true },
      }),
      this.db.task.findMany({ where: { caseId } }),
      this.db.approval.findMany({ where: { caseId } }),
      this.db.derivativeLink.findMany({ where: { evidenceId: { in: ids } } }),
    ]);
    const runs = links.length
      ? await this.db.analysisRun.findMany({ where: { jobId: { in: links.map((l) => l.jobId) } } })
      : [];
    const stamped = new Set(tsa.map((t) => t.evidenceId));
    const latestCert = new Map<string, (typeof certs)[number]>();
    for (const c of certs) {
      const k = `${c.evidenceId}:${c.part}`;
      if (!latestCert.has(k)) latestCert.set(k, c);
    }
    return {
      now: new Date(),
      evidence: evs.map((e) => ({
        id: e.id,
        code: e.code,
        title: e.title,
        kind: e.kind,
        mediaType: e.mediaType,
        sensitivity: e.sensitivity,
        sha256: e.sha256,
        parentId: e.parentId,
        deviceId: e.deviceId,
        currentHolderOrg: e.currentHolderOrg,
        currentHolderUserId: e.currentHolderUserId,
        pendingSeq: e.pendingSeq,
        capturedAt: e.metadata?.capturedAt ?? null,
        capturedAtSource: e.metadata?.capturedAtSource ?? null,
        hasLocation:
          !!e.metadata && e.metadata.locationSource !== 'NONE' && e.metadata.lat !== null,
        hasTsa: stamped.has(e.id),
        createdAt: e.createdAt,
      })),
      custody: custody.map((c) => ({
        evidenceId: c.evidenceId,
        seq: c.seq,
        type: c.type,
        actorRole: c.actorRole,
        fromOrg: c.fromOrg,
        toOrg: c.toOrg,
        refSeq: c.refSeq,
        occurredAt: c.occurredAt,
      })),
      checks,
      certificates: [...latestCert.values()],
      tasks: tasks.map((t) => ({
        id: t.id,
        title: t.title,
        kind: t.kind,
        status: t.status,
        evidenceIds: t.evidenceIds,
      })),
      approvals: approvals.map((a) => ({
        evidenceId: a.evidenceId,
        kind: a.kind,
        status: a.status,
        executedSeq: a.executedSeq,
      })),
      derivatives: links.map((l) => {
        const run = runs.find((r) => r.jobId === l.jobId && r.pipeline === l.pipeline);
        return {
          evidenceId: l.evidenceId,
          parentId: l.parentId,
          run: run
            ? {
                toolVersion: run.toolVersion,
                configSha256: run.configSha256,
                inputSha256: run.inputSha256,
                outputSha256: run.outputSha256,
              }
            : null,
        };
      }),
    };
  }
}
