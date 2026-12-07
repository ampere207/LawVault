/**
 * Dossier render model (spec §15.1). Pure: the service loads records, this shapes what the PDF prints. Rules:
 * missing data stays null (the template prints "missing"); machine suggestions go to the appendix, only
 * investigator-confirmed links to the main findings; times are printed with their source.
 */
import type { sec63Template } from '../legal/sec63/template';

type Sec63Tpl = ReturnType<typeof sec63Template>;

export const GENERATOR = 'lawvault-dossier/1.0.0';

export interface ComplianceLike {
  ruleSet: string;
  evaluatedAt: string;
  notice: string;
  summary: {
    blockers: number;
    warnings: number;
    info: number;
    notEvaluated: number;
    passed: number;
  };
  results: Array<{
    ruleId: string;
    title: string;
    severity: 'INFO' | 'WARN' | 'BLOCKER';
    status: 'PASS' | 'FLAG' | 'NOT_EVALUATED';
    message: string;
    remediation: string;
    legalRef: {
      citation: string;
      title: string | null;
      inCorpus: boolean;
      sourceKey: string | null;
      versionNote: string | null;
    } | null;
    findings: Array<{ evidenceIds: string[]; detail: string }>;
  }>;
}

export interface ModelEvidence {
  id: string;
  code: string;
  title: string;
  originalFilename: string;
  mediaType: string;
  kind: string;
  source: string;
  sizeBytes: bigint;
  sha256: string;
  parentId: string | null;
  integrity: string;
  registeredTxId: string | null;
  holderOrg: string | null;
  holderName: string | null;
  capturedAt: Date | null;
  capturedAtSource: string | null;
  capturedAtUncertaintySec: number | null;
  lat: number | null;
  lon: number | null;
  accuracyM: number | null;
  locationSource: string | null;
}

export interface ModelInput {
  dossier: { id: string; code: string; generatedAt: Date; scopeNote: string };
  generatedBy: { name: string; org: string; role: string };
  case: {
    code: string;
    title: string;
    policeStation: string;
    firNumber: string | null;
    offenceSections: string[];
  };
  compliance: ComplianceLike;
  evidence: ModelEvidence[];
  custody: Array<{
    evidenceId: string;
    seq: number;
    type: string;
    actorOrg: string;
    actorName: string;
    actorRole: string;
    fromOrg: string | null;
    toOrg: string | null;
    reason: string | null;
    result: string | null;
    ledgerTxId: string;
    blockNumber: bigint | null;
    occurredAt: Date;
  }>;
  lineage: Array<{
    evidenceId: string;
    parentId: string;
    pipeline: string;
    tool: string | null;
    toolVersion: string | null;
    model: string | null;
    configSha256: string | null;
  }>;
  correlations: Array<{
    aId: string;
    bId: string;
    relation: string;
    status: string;
    confidence: number;
    engine: string;
    modelVersion: string;
    reviewedBy: string | null;
    reviewNote: string | null;
  }>;
  anomalies: Array<{
    evidenceId: string;
    kind: string;
    rule: string;
    status: string;
    score: number;
    summary: string;
    engine: string;
    modelVersion: string;
    limitations: string;
  }>;
  certificates: Array<{
    evidenceId: string;
    part: 'A' | 'B';
    version: number;
    status: string;
    templateVersion: string;
    contentSha256: string;
    fields: Record<string, string | string[]>;
  }>;
  sec63: Sec63Tpl;
  anchors: Array<{ batchId: string; network: string; root: string; tx: string; explorer: string }>;
}

const iso = (d: Date) => d.toISOString().replace(/\.\d{3}Z$/, 'Z');

export function humanSize(n: bigint): string {
  const v = Number(n);
  if (v < 1024) return `${v} B`;
  const units = ['KB', 'MB', 'GB', 'TB'];
  let x = v / 1024;
  let i = 0;
  while (x >= 1024 && i < units.length - 1) {
    x /= 1024;
    i += 1;
  }
  return `${x.toFixed(1)} ${units[i]}`;
}

const PROVENANCE: Record<string, string> = {
  DEVICE_SIGNED: 'Device-signed capture',
  WEB_UPLOAD: 'Web upload',
  DERIVED: 'Derivative',
  IMPORTED: 'Imported',
};

function location(e: ModelEvidence): string | null {
  if (e.lat === null || e.lon === null || !e.locationSource || e.locationSource === 'NONE')
    return null;
  const acc = e.accuracyM === null ? 'accuracy unknown' : `±${Math.round(e.accuracyM)} m`;
  return `${e.lat.toFixed(5)}, ${e.lon.toFixed(5)} (${acc}; ${e.locationSource}, a claim)`;
}

function capture(e: ModelEvidence): { at: string | null; source: string | null } {
  if (!e.capturedAt) return { at: null, source: null };
  const u = e.capturedAtUncertaintySec;
  return {
    at: iso(e.capturedAt) + (u ? ` ±${u}s` : ''),
    source: e.capturedAtSource ?? 'source unknown',
  };
}

/** The printed lines of a certificate part with the saved values in place of each blank. */
export function certificateLines(
  t: Sec63Tpl,
  part: 'A' | 'B',
  fields: Record<string, string | string[]>,
): string[] {
  return t.parts[part].lines.map((line) =>
    line.replace(/\{([a-zA-Z]+)\}/g, (_, key: string) => {
      const f = t.fields[key];
      const v = fields[key];
      if (f?.type === 'multi') {
        const ticked = Array.isArray(v) ? v : [];
        return (f.options ?? []).map((o) => `[${ticked.includes(o) ? 'x' : ' '}] ${o}`).join('   ');
      }
      return typeof v === 'string' && v.trim() ? v : '__________';
    }),
  );
}

export function buildModel(i: ModelInput) {
  const byId = new Map(i.evidence.map((e) => [e.id, e]));
  const code = (id: string) => byId.get(id)?.code ?? id;
  const inScope = (id: string) => byId.has(id);

  const custody = i.evidence.map((e) => ({
    code: e.code,
    title: e.title,
    events: i.custody
      .filter((c) => c.evidenceId === e.id)
      .sort((a, b) => a.seq - b.seq)
      .map((c) => ({
        seq: c.seq,
        type: c.type,
        detail: [
          c.fromOrg && c.toOrg ? `${c.fromOrg} → ${c.toOrg}` : c.toOrg ? `to ${c.toOrg}` : '',
          c.result ? `result ${c.result}` : '',
          c.reason ? `reason: ${c.reason}` : '',
        ]
          .filter(Boolean)
          .join(' · '),
        org: c.actorOrg,
        actor: `${c.actorName} (${c.actorRole})`,
        at: iso(c.occurredAt),
        txId: c.ledgerTxId,
        block: c.blockNumber === null ? 'block not recorded' : `block ${c.blockNumber}`,
      })),
  }));

  const pairs = i.correlations.filter((c) => inScope(c.aId) && inScope(c.bId));
  const certs = i.certificates.filter((c) => inScope(c.evidenceId));
  const refs = new Map<string, { citation: string; title: string | null; source: string }>();
  for (const r of i.compliance.results)
    if (r.legalRef && !refs.has(r.legalRef.citation))
      refs.set(r.legalRef.citation, {
        citation: r.legalRef.citation,
        title: r.legalRef.inCorpus ? r.legalRef.title : null,
        source: r.legalRef.inCorpus
          ? `${r.legalRef.sourceKey ?? 'unknown source'}${r.legalRef.versionNote ? ` (${r.legalRef.versionNote})` : ''}`
          : 'not in the loaded corpus',
      });
  if (certs.length)
    refs.set('BSA 2023 Schedule', {
      citation: 'BSA 2023 Schedule (s.63(4)(c))',
      title: i.sec63.source.reference,
      source: `${i.sec63.source.key} sha256:${i.sec63.source.sha256.slice(0, 16)}…, template ${i.sec63.version}`,
    });

  return {
    dossier: {
      id: i.dossier.id,
      code: i.dossier.code,
      generatedAt: iso(i.dossier.generatedAt),
      generator: GENERATOR,
      contentSha256: '',
      scopeNote: i.dossier.scopeNote,
      verifyUrl: '',
    },
    tsa: null as null | { name: string; genTime: string },
    generatedBy: i.generatedBy,
    case: {
      code: i.case.code,
      title: i.case.title,
      policeStation: i.case.policeStation,
      firNumber: i.case.firNumber,
      offenceSections: i.case.offenceSections,
    },
    compliance: {
      ruleSet: i.compliance.ruleSet,
      evaluatedAt: i.compliance.evaluatedAt,
      notice: i.compliance.notice,
      summary: i.compliance.summary,
      results: i.compliance.results.map((r) => ({
        ruleId: r.ruleId,
        title: r.title,
        severity: r.severity,
        status: r.status,
        message: r.message,
        remediation: r.remediation,
        legalRef: r.legalRef
          ? {
              citation: r.legalRef.citation,
              title: r.legalRef.title,
              inCorpus: r.legalRef.inCorpus,
            }
          : null,
        findings: r.findings.map((f) => ({ detail: f.detail })),
      })),
    },
    evidence: i.evidence.map((e) => {
      const c = capture(e);
      return {
        code: e.code,
        title: e.title,
        originalFilename: e.originalFilename,
        mediaType: e.mediaType,
        kind: e.kind,
        provenance: PROVENANCE[e.source] ?? e.source,
        size: humanSize(e.sizeBytes),
        sha256: e.sha256,
        capturedAt: c.at,
        capturedAtSource: c.source,
        location: location(e),
        holder: e.holderOrg ? `${e.holderOrg}${e.holderName ? ` · ${e.holderName}` : ''}` : null,
        integrity: e.integrity,
      };
    }),
    custody,
    lineage: i.lineage
      .filter((l) => inScope(l.evidenceId))
      .map((l) => ({
        code: code(l.evidenceId),
        parentCode: code(l.parentId),
        pipeline: l.pipeline,
        tool: l.tool ?? 'tool not recorded',
        toolVersion: l.toolVersion ?? '',
        model: l.model,
        configSha256: l.configSha256,
      })),
    findings: {
      confirmed: pairs
        .filter((c) => c.status === 'CONFIRMED')
        .map((c) => ({
          a: code(c.aId),
          b: code(c.bId),
          relation: c.relation,
          by: c.reviewedBy ?? 'reviewer not recorded',
          note: c.reviewNote,
        })),
      suggested: pairs
        .filter((c) => c.status === 'SUGGESTED')
        .map((c) => ({
          a: code(c.aId),
          b: code(c.bId),
          relation: c.relation,
          confidence: c.confidence.toFixed(2),
          model: `${c.engine} ${c.modelVersion}`,
        })),
    },
    anomalies: i.anomalies
      .filter((a) => inScope(a.evidenceId) && a.status !== 'DISMISSED')
      .map((a) => ({
        status: a.status === 'OPEN' ? 'FLAGGED FOR REVIEW' : a.status,
        code: code(a.evidenceId),
        kind: a.kind,
        rule: a.rule,
        summary: a.summary,
        engine: a.engine,
        modelVersion: a.modelVersion,
        score: a.score.toFixed(2),
        limitations: a.limitations,
      })),
    certificates: certs.map((c) => ({
      code: code(c.evidenceId),
      partTitle: `${i.sec63.parts[c.part].title} ${i.sec63.parts[c.part].filledBy}`,
      status: c.status,
      version: c.version,
      filledBy: c.part === 'A' ? 'Producing party' : 'Expert',
      templateVersion: c.templateVersion,
      contentSha256: c.contentSha256,
      lines: certificateLines(i.sec63, c.part, c.fields),
    })),
    legalRefs: [...refs.values()],
    anchors: i.anchors,
    limitations: [
      'Hashes and ledger records show that the registered bytes have not changed since registration. They do not show that the content is true or complete.',
      'Capture times and locations from devices are claims. Only an RFC 3161 timestamp shows a time from an outside authority.',
      'Compliance results come from project-written rules that counsel has not reviewed. A pass is not a legal finding.',
      'Screening and correlation results are leads for a person to review, not findings.',
      'The PDF signature uses a LawVault demo certificate authority, not a CCA-licensed one.',
      'Revoking access cannot recall copies that were already downloaded.',
    ],
    verification: [
      'Scan the QR code on the cover, or open the verify link, to see the registered PDF and manifest hashes for this dossier.',
      'Compute the SHA-256 of this PDF file and compare it with the registered PDF hash.',
      'Check the manifest file (dossier-manifest.json): its JCS-canonical SHA-256 must match the registered manifest hash, and its Ed25519 signature must verify with the key published at /public/keys.',
      'For each item, compare the SHA-256 in the evidence register with the item you received, and its ledger transaction with the ledger.',
    ],
  };
}

export type DossierModel = ReturnType<typeof buildModel>;
