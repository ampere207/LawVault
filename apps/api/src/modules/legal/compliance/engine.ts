import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { parse as parseYaml } from 'yaml';
import { z } from 'zod';

/**
 * Procedural compliance rule engine (spec §14.4). Pure: the service loads a {@link CaseSnapshot} and the engine
 * evaluates every rule against it. A rule either passes, flags findings, or says it could not be evaluated; it
 * never guesses data it does not have.
 */

const Rule = z.object({
  id: z.string().regex(/^R-[A-Z0-9-]+$/),
  title: z.string().min(3),
  legalRef: z
    .object({ act: z.string(), section: z.string(), subsection: z.string().optional() })
    .optional(),
  severity: z.enum(['INFO', 'WARN', 'BLOCKER']),
  appliesTo: z.enum(['case', 'evidence', 'task']),
  check: z.string(),
  params: z.record(z.string(), z.number()).default({}),
  message: z.string().min(3),
  remediation: z.string().min(3),
  verifiedByCounsel: z.boolean(),
});
const RuleFile = z.object({
  ruleSet: z.string().regex(/^compliance-\d{4}\.\d{2}\.\d+$/),
  rules: z.array(Rule).min(1),
});
export type ComplianceRule = z.infer<typeof Rule>;
export type RuleSet = z.infer<typeof RuleFile>;

export interface SnapEvidence {
  id: string;
  code: string;
  title: string;
  kind: 'ORIGINAL' | 'DERIVATIVE';
  mediaType: string;
  sensitivity: 'NORMAL' | 'RESTRICTED' | 'SEALED';
  sha256: string;
  parentId: string | null;
  deviceId: string | null;
  currentHolderOrg: string | null;
  currentHolderUserId: string | null;
  pendingSeq: number | null;
  capturedAt: Date | null;
  capturedAtSource: string | null;
  hasLocation: boolean;
  hasTsa: boolean;
  createdAt: Date;
}
export interface SnapCustody {
  evidenceId: string;
  seq: number;
  type: string;
  actorRole: string;
  fromOrg: string | null;
  toOrg: string | null;
  refSeq: number | null;
  occurredAt: Date;
}
export interface SnapTask {
  id: string;
  title: string;
  kind: 'GENERAL' | 'SEARCH_SEIZURE' | 'SCENE_VISIT';
  status: 'OPEN' | 'DONE' | 'CANCELLED';
  evidenceIds: string[];
}
export interface SnapDerivative {
  evidenceId: string;
  parentId: string;
  run: {
    toolVersion: string;
    configSha256: string;
    inputSha256: string[];
    outputSha256: string[];
  } | null;
}
export interface CaseSnapshot {
  now: Date;
  evidence: SnapEvidence[];
  custody: SnapCustody[];
  checks: Array<{ evidenceId: string; result: 'PASS' | 'FAIL' | 'UNAVAILABLE'; checkedAt: Date }>;
  /** Latest saved version of each certificate part. */
  certificates: Array<{ evidenceId: string; part: 'A' | 'B'; status: 'DRAFT' | 'FINAL' }>;
  tasks: SnapTask[];
  approvals: Array<{
    evidenceId: string;
    kind: string;
    status: string;
    executedSeq: number | null;
  }>;
  derivatives: SnapDerivative[];
}

export interface Finding {
  evidenceIds: string[];
  taskIds: string[];
  detail: string;
}
export interface RuleOutcome {
  status: 'PASS' | 'FLAG' | 'NOT_EVALUATED';
  findings: Finding[];
}
type Check = (s: CaseSnapshot, params: Record<string, number>) => RuleOutcome;

const HOUR = 3600_000;
const ev = (e: SnapEvidence, detail: string): Finding => ({
  evidenceIds: [e.id],
  taskIds: [],
  detail: `${e.code}: ${detail}`,
});
const outcome = (findings: Finding[]): RuleOutcome => ({
  status: findings.length ? 'FLAG' : 'PASS',
  findings,
});
const originals = (s: CaseSnapshot) => s.evidence.filter((e) => e.kind === 'ORIGINAL');
const finalCert = (s: CaseSnapshot, id: string, part: 'A' | 'B') =>
  s.certificates.some((c) => c.evidenceId === id && c.part === part && c.status === 'FINAL');
const custodyOf = (s: CaseSnapshot, id: string) =>
  s.custody.filter((c) => c.evidenceId === id).sort((a, b) => a.seq - b.seq);
const isVideo = (s: CaseSnapshot, id: string) =>
  s.evidence.some((e) => e.id === id && e.mediaType === 'VIDEO');
const hours = (ms: number) => Math.floor(ms / HOUR);

export const CHECKS: Record<string, Check> = {
  sec63PartA: (s) =>
    outcome(
      originals(s)
        .filter((e) => !finalCert(s, e.id, 'A'))
        .map((e) => ev(e, 'no final Part A')),
    ),

  sec63PartB: (s) =>
    outcome(
      s.evidence
        .filter((e) =>
          custodyOf(s, e.id).some((c) => c.type === 'TRANSFER_ACCEPTED' && c.toOrg === 'FSL'),
        )
        .filter((e) => !finalCert(s, e.id, 'B'))
        .map((e) => ev(e, 'was in FSL custody; no final Part B')),
    ),

  bnss105: (s) =>
    outcome(
      s.tasks
        .filter((t) => t.kind === 'SEARCH_SEIZURE' && t.status === 'DONE')
        .filter((t) => !t.evidenceIds.some((id) => isVideo(s, id)))
        .map((t) => ({
          evidenceIds: t.evidenceIds,
          taskIds: [t.id],
          detail: `Task "${t.title}": ${t.evidenceIds.length} item(s) linked, none of them video`,
        })),
    ),

  // Applicability (punishment of 7+ years, State notification date) is not data LawVault holds: never evaluated.
  bnss176: (s) => ({
    status: 'NOT_EVALUATED',
    findings: s.tasks
      .filter((t) => t.kind === 'SCENE_VISIT' && t.status !== 'CANCELLED')
      .map((t) => ({
        evidenceIds: t.evidenceIds,
        taskIds: [t.id],
        detail: `Scene-visit task "${t.title}" (${t.status}): ${
          t.evidenceIds.some((id) => isVideo(s, id)) ? 'video linked' : 'no video linked'
        }`,
      })),
  }),

  custodyGap: (s, p) => {
    const limit = (p.hours ?? 48) * HOUR;
    const found: Finding[] = [];
    for (const e of s.evidence) {
      const events = custodyOf(s, e.id);
      const last = events.at(-1);
      if (e.pendingSeq !== null) {
        const started = events.find((c) => c.seq === e.pendingSeq)?.occurredAt;
        if (started && s.now.getTime() - started.getTime() > limit)
          found.push(ev(e, `transfer pending for ${hours(s.now.getTime() - started.getTime())} h`));
      } else if (!e.currentHolderOrg) {
        const since = (last?.occurredAt ?? e.createdAt).getTime();
        if (s.now.getTime() - since > limit)
          found.push(ev(e, `no recorded holder for ${hours(s.now.getTime() - since)} h`));
      }
    }
    return outcome(found);
  },

  custodyAck: (s) => {
    const found: Finding[] = [];
    for (const e of s.evidence) {
      const events = custodyOf(s, e.id);
      for (const t of events.filter((c) => c.type === 'TRANSFER_INITIATED')) {
        const closed = events.some(
          (c) =>
            c.refSeq === t.seq &&
            ['TRANSFER_ACCEPTED', 'TRANSFER_REJECTED', 'TRANSFER_CANCELLED'].includes(c.type),
        );
        if (!closed) found.push(ev(e, `transfer #${t.seq} to ${t.toOrg ?? '?'} not acknowledged`));
      }
    }
    return outcome(found);
  },

  integrityRecent: (s, p) => {
    const limit = (p.days ?? 30) * 24 * HOUR;
    return outcome(
      s.evidence.flatMap((e) => {
        const latest = s.checks
          .filter((c) => c.evidenceId === e.id)
          .sort((a, b) => b.checkedAt.getTime() - a.checkedAt.getTime())[0];
        if (!latest) return [ev(e, 'never checked')];
        if (latest.result !== 'PASS') return [ev(e, `latest check is ${latest.result}`)];
        if (s.now.getTime() - latest.checkedAt.getTime() > limit)
          return [ev(e, `last PASS on ${latest.checkedAt.toISOString().slice(0, 10)}`)];
        return [];
      }),
    );
  },

  integrityFail: (s) =>
    outcome(
      s.evidence.flatMap((e) => {
        const fails = s.checks.filter((c) => c.evidenceId === e.id && c.result === 'FAIL');
        return fails.length
          ? [
              ev(
                e,
                `${fails.length} failed check(s), first on ${fails[0]?.checkedAt.toISOString()}`,
              ),
            ]
          : [];
      }),
    ),

  tsTrust: (s) =>
    outcome(
      s.evidence
        .filter(
          (e) => (e.capturedAtSource === 'DEVICE' || e.capturedAtSource === 'EXIF') && !e.hasTsa,
        )
        .map((e) => ev(e, `capture time from ${e.capturedAtSource}, no TSA token`)),
    ),

  approvalRelease: (s) => {
    const found: Finding[] = [];
    const executed = (id: string, kind: string, seq: number) =>
      s.approvals.some(
        (a) =>
          a.evidenceId === id &&
          a.kind === kind &&
          a.status === 'EXECUTED' &&
          a.executedSeq === seq,
      );
    for (const e of s.evidence.filter((x) => x.sensitivity !== 'NORMAL')) {
      for (const c of custodyOf(s, e.id)) {
        // The supervisor is the approver: a transfer they start carries their own authority (as on the ledger).
        if (c.actorRole === 'SUPERVISOR') continue;
        if (
          c.type === 'TRANSFER_INITIATED' &&
          c.fromOrg === 'POLICE' &&
          c.toOrg !== 'POLICE' &&
          !executed(e.id, 'TRANSFER', c.seq)
        )
          found.push(
            ev(
              e,
              `${e.sensitivity} item: transfer #${c.seq} to ${c.toOrg} without an executed approval`,
            ),
          );
        if (c.type === 'DISPOSED' && !executed(e.id, 'DISPOSITION', c.seq))
          found.push(
            ev(e, `${e.sensitivity} item: disposed (#${c.seq}) without an executed approval`),
          );
      }
    }
    return outcome(found);
  },

  derivProv: (s) => {
    const byId = new Map(s.evidence.map((e) => [e.id, e]));
    return outcome(
      s.evidence
        .filter((e) => e.kind === 'DERIVATIVE')
        .flatMap((e) => {
          const d = s.derivatives.find((x) => x.evidenceId === e.id);
          const parent = d ? byId.get(d.parentId) : undefined;
          const missing: string[] = [];
          if (!d) missing.push('derivation link');
          else {
            if (d.parentId !== e.parentId) missing.push('parent link matching the item');
            if (!d.run) missing.push('analysis run');
            else {
              if (!d.run.toolVersion) missing.push('tool version');
              if (!/^[0-9a-f]{64}$/.test(d.run.configSha256)) missing.push('config hash');
              if (parent && !d.run.inputSha256.includes(parent.sha256))
                missing.push('parent hash as input');
              if (!d.run.outputSha256.includes(e.sha256)) missing.push('own hash as output');
            }
          }
          return missing.length ? [ev(e, `missing ${missing.join(', ')}`)] : [];
        }),
    );
  },

  metaMissing: (s) =>
    outcome(
      originals(s).flatMap((e) => {
        const gaps = [
          ...(e.capturedAt ? [] : ['capture time']),
          ...(e.hasLocation ? [] : ['location']),
          ...(e.deviceId ? [] : ['device']),
        ];
        return gaps.length ? [ev(e, `missing ${gaps.join(', ')}`)] : [];
      }),
    ),
};

export function parseRuleSet(yamlText: string): RuleSet {
  const r = RuleFile.parse(parseYaml(yamlText));
  const ids = new Set<string>();
  for (const rule of r.rules) {
    if (ids.has(rule.id)) throw new Error(`duplicate rule ${rule.id}`);
    ids.add(rule.id);
    if (!CHECKS[rule.check]) throw new Error(`rule ${rule.id}: unknown check ${rule.check}`);
  }
  return r;
}

let cached: RuleSet | null = null;
/** The rule set shipped with the API (copied next to the compiled file by the build). */
export function complianceRules(): RuleSet {
  cached ??= parseRuleSet(readFileSync(join(__dirname, 'rules.yaml'), 'utf8'));
  return cached;
}

export function evaluate(rules: RuleSet, s: CaseSnapshot) {
  return rules.rules.map((rule) => {
    const check = CHECKS[rule.check];
    if (!check) throw new Error(`unknown check ${rule.check}`);
    return { rule, ...check(s, rule.params) };
  });
}
