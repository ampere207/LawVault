import { Injectable } from '@nestjs/common';
import { Problem } from '../../common/problem';
import type { CopilotRecord, CopilotToolInput, CopilotToolName } from '../../contracts/copilot';
import type { z } from 'zod';
import type { Evidence, EvidenceMetadata, Task } from '../../generated/prisma/client';
import { PrismaService } from '../../infra/prisma.service';
import { can, type Actor, type ResourceCtx } from '../../policy/policy';
import { caseCtx, evidenceShared, type LoadedCase } from '../cases/case-access.service';
import { LegalService } from '../legal/legal.service';
import type { ScopeClaims } from './scope-token';

type Tool = z.infer<typeof CopilotToolName>;

/** India has no daylight saving: display time is UTC+05:30 all year. */
const IST_OFFSET_MIN = 330;
const TEXT_KINDS = ['OCR_TEXT', 'TRANSCRIPT', 'DOC_TEXT', 'PLATES', 'ENTITIES'] as const;
const SOURCE_OF: Record<(typeof TEXT_KINDS)[number], CopilotRecord['source']> = {
  OCR_TEXT: 'OCR',
  TRANSCRIPT: 'TRANSCRIPT',
  DOC_TEXT: 'DOC_TEXT',
  PLATES: 'OCR',
  ENTITIES: 'OCR',
};
const MAX_TEXT = 1200;
/** Section references in a question: BNS 106, BNS §106(2), IPC section 304A, CrPC s. 154. */
const NAMED_SECTION = /\b(BNSS|BNS|BSA|IPC|CRPC|IEA)\s*(?:§|s\.|section)?\s*(\d+[A-Z]?)\b/gi;
const STOP = new Set(
  'a an and are at be by did do does for from had has have how in is it its of on or the this that to was were what when where which who why with any all about there their them they into between show tell me list give case items item evidence'.split(
    ' ',
  ),
);

// Short refs come from the random tail of the UUIDv7. Its head is the creation time, so items created in the same
// minute would share a head-based ref.
const tail = (id: string) => id.replace(/-/g, '').slice(-8).toLowerCase();
export const taskRef = (id: string) => `LV-TSK-${tail(id)}`;
export const correlationRef = (id: string) => `LV-COR-${tail(id)}`;
/** Crude suffix stripping so "repaired" finds "repair" (terms are matched as substrings). */
const stem = (t: string) => {
  const s = t.replace(/(?:ing|ed|es|s)$/, '');
  return s.length >= 4 ? s : t;
};
/** Plates, phone numbers and codes compare without spaces, dashes or case. */
export const norm = (s: string) => s.toUpperCase().replace(/[^A-Z0-9]/g, '');

function ist(d: Date): string {
  const t = new Date(d.getTime() + IST_OFFSET_MIN * 60_000).toISOString();
  return `${t.slice(0, 10)} ${t.slice(11, 16)} IST`;
}
function minuteOfDayIst(d: Date): number {
  return (d.getUTCHours() * 60 + d.getUTCMinutes() + IST_OFFSET_MIN) % 1440;
}
const hhmm = (s: string) => Number(s.slice(0, 2)) * 60 + Number(s.slice(3, 5));
const clip = (s: string, n = MAX_TEXT) => (s.length > n ? `${s.slice(0, n)} …[truncated]` : s);

type Ev = Evidence & { metadata: EvidenceMetadata | null };

interface Scope {
  actor: Actor;
  c: LoadedCase;
  ctx: ResourceCtx;
}

/**
 * Read-only data access for the copilot orchestrator (spec §16.2). Every call presents a scope token; the case must
 * be in it, and the API re-runs the policy for the token's user on every call (membership removed or account
 * suspended → refused at once). Evidence fields follow `evidence.viewMeta`; extracted text follows
 * `evidence.viewContent` (SEALED items' text is withheld). Text that came from people or evidence is marked untrusted.
 */
@Injectable()
export class CopilotTools {
  constructor(
    private readonly db: PrismaService,
    private readonly legal: LegalService,
  ) {}

  async run(tool: Tool, claims: ScopeClaims, input: CopilotToolInput) {
    const actor = await this.actorOf(claims);
    if (tool === 'search_legal') {
      // The legal corpus is global (spec §16.2) but the caller must still hold a valid case scope.
      if (!claims.cases.length) throw new Problem(403, 'SCOPE_CASE', 'No case in scope');
      return { records: await this.searchLegal(input.query ?? '', input.limit) };
    }
    const scope = await this.scope(actor, claims, input.caseId);
    switch (tool) {
      case 'case_brief':
        return { records: await this.caseBrief(scope) };
      case 'get_timeline':
        return { records: await this.timeline(scope, input) };
      case 'search_records':
        return { records: await this.search(scope, input.query ?? '', input.limit) };
      case 'find_entity':
        return { records: await this.findEntity(scope, input.query ?? '', input.limit) };
      case 'get_evidence':
        return { records: await this.evidence(scope, input.ref ?? '') };
      case 'get_custody':
        return { records: await this.custody(scope, input.ref ?? '') };
      case 'get_correlation':
        return { records: await this.correlations(scope, input.ref) };
      case 'list_tasks':
        return { records: await this.tasks(scope) };
    }
  }

  // ---- scope ----

  private async actorOf(claims: ScopeClaims): Promise<Actor> {
    const u = await this.db.user.findUnique({ where: { id: claims.sub }, include: { org: true } });
    if (!u || u.status !== 'ACTIVE')
      throw new Problem(403, 'FORBIDDEN', 'Not allowed', 'ACCOUNT_NOT_ACTIVE');
    return { userId: u.id, org: u.org.code, roles: u.roles, status: u.status, mfa: claims.mfa };
  }

  private async scope(actor: Actor, claims: ScopeClaims, caseId?: string): Promise<Scope> {
    if (!caseId || !claims.cases.includes(caseId))
      throw new Problem(403, 'SCOPE_CASE', 'Case not in scope');
    const c = await this.db.case.findUnique({ where: { id: caseId }, include: { org: true } });
    if (!c) throw new Problem(404, 'NOT_FOUND', 'Case not found');
    const m = await this.db.caseMember.findFirst({
      where: { caseId, userId: actor.userId, removedAt: null },
    });
    const ctx = caseCtx(actor, c, m);
    const d = can(actor, 'copilot.query', ctx);
    if (!d.allow) throw new Problem(403, 'FORBIDDEN', 'Not allowed', d.reason);
    return { actor, c, ctx };
  }

  private itemCtx(s: Scope, ev: Evidence): ResourceCtx {
    return { ...s.ctx, sensitivity: ev.sensitivity, sharedWithActor: evidenceShared(s.actor, ev) };
  }

  private async items(s: Scope): Promise<Ev[]> {
    const rows = await this.db.evidence.findMany({
      where: { caseId: s.c.id },
      include: { metadata: true },
      orderBy: { createdAt: 'asc' },
    });
    return rows.filter((ev) => can(s.actor, 'evidence.viewMeta', this.itemCtx(s, ev)).allow);
  }

  /** Extracted text the actor may read, per item. SEALED (without approval) and shredded items are withheld. */
  private async texts(s: Scope, evs: Ev[]) {
    const readable = evs.filter(
      (ev) => !ev.shreddedAt && can(s.actor, 'evidence.viewContent', this.itemCtx(s, ev)).allow,
    );
    const rows = readable.length
      ? await this.db.extractedContent.findMany({
          where: { evidenceId: { in: readable.map((e) => e.id) }, kind: { in: [...TEXT_KINDS] } },
          orderBy: { createdAt: 'asc' },
        })
      : [];
    const withheld = new Set(evs.filter((e) => !readable.includes(e)).map((e) => e.id));
    return { rows, withheld };
  }

  // ---- record builders ----

  private evidenceRecord(ev: Ev): CopilotRecord {
    const m = ev.metadata;
    const when = m?.capturedAt
      ? `Captured ${ist(m.capturedAt)} (claim from ${m.capturedAtSource ?? 'unknown source'}${
          m.capturedAtUncertaintySec != null ? `, ±${m.capturedAtUncertaintySec} s` : ''
        }).`
      : 'Capture time not recorded.';
    const where =
      m?.lat != null && m.lon != null
        ? `Location claim ${m.lat.toFixed(5)}, ${m.lon.toFixed(5)}${
            m.accuracyM != null ? ` (±${Math.round(m.accuracyM)} m` : ' ('
          }${m.accuracyM != null ? ', ' : ''}${m.locationSource}).`
        : 'Location not recorded.';
    const lines = [
      `Evidence ${ev.code}: "${ev.title}" (${ev.mediaType.toLowerCase()}, ${ev.kind.toLowerCase()}).`,
      when,
      where,
      `Received ${ist(m?.receivedAt ?? ev.createdAt)}. Integrity ${ev.integrity}; status ${ev.status}; held by ${
        ev.currentHolderOrg ?? 'nobody yet'
      }.`,
      ev.description ? `Description: ${ev.description}` : '',
      m?.userNotes ? `Officer notes: ${m.userNotes}` : '',
      m?.missingFields.length ? `Missing fields: ${m.missingFields.join(', ')}.` : '',
    ];
    return {
      ref: ev.code,
      kind: 'EVIDENCE',
      source: 'METADATA',
      untrusted: true,
      caseId: ev.caseId,
      targetId: ev.id,
      label: ev.title,
      at: m?.capturedAt?.toISOString() ?? null,
      lat: m?.lat ?? null,
      lon: m?.lon ?? null,
      text: clip(lines.filter(Boolean).join(' ')),
    };
  }

  private textRecord(
    ev: Ev,
    kind: (typeof TEXT_KINDS)[number],
    text: string | null,
    content: unknown,
  ): CopilotRecord {
    const body =
      text ??
      (kind === 'PLATES'
        ? `Plates read: ${JSON.stringify((content as { plates?: unknown })?.plates ?? [])}`
        : JSON.stringify(content ?? {}));
    return {
      ref: ev.code,
      kind: 'EVIDENCE',
      source: SOURCE_OF[kind],
      untrusted: true,
      caseId: ev.caseId,
      targetId: ev.id,
      label: `${ev.title} (${kind.toLowerCase().replace('_', ' ')})`,
      at: ev.metadata?.capturedAt?.toISOString() ?? null,
      lat: null,
      lon: null,
      text: clip(`Extracted ${kind.toLowerCase().replace('_', ' ')} of ${ev.code}: ${body}`),
    };
  }

  private withheldRecord(ev: Ev): CopilotRecord {
    return {
      ref: ev.code,
      kind: 'EVIDENCE',
      source: 'METADATA',
      untrusted: false,
      caseId: ev.caseId,
      targetId: ev.id,
      label: ev.title,
      at: null,
      lat: null,
      lon: null,
      text: `Extracted text of ${ev.code} is withheld (${ev.shreddedAt ? 'disposed' : ev.sensitivity.toLowerCase()} item).`,
    };
  }

  private taskRecord(t: Task): CopilotRecord {
    return {
      ref: taskRef(t.id),
      kind: 'TASK',
      source: 'TASK',
      untrusted: true,
      caseId: t.caseId,
      targetId: t.id,
      label: t.title,
      at: t.dueAt?.toISOString() ?? null,
      lat: t.lat,
      lon: t.lon,
      text: clip(
        [
          `Task ${taskRef(t.id)}: "${t.title}" (${t.kind}, ${t.status}).`,
          t.dueAt ? `Due ${ist(t.dueAt)}.` : 'No due date.',
          `Area ${t.lat.toFixed(5)}, ${t.lon.toFixed(5)} within ${t.radiusM} m.`,
          t.assigneeId ? 'Assigned.' : 'Not assigned.',
          t.instructions ? `Instructions: ${t.instructions}` : '',
          t.completedAt ? `Completed ${ist(t.completedAt)}.` : '',
          t.completionNote ? `Completion note: ${t.completionNote}` : '',
        ]
          .filter(Boolean)
          .join(' '),
      ),
    };
  }

  // ---- tools ----

  private async caseBrief(s: Scope): Promise<CopilotRecord[]> {
    const evs = await this.items(s);
    const tasks = await this.db.task.findMany({ where: { caseId: s.c.id } });
    const sugg = await this.db.correlationSuggestion.groupBy({
      by: ['status'],
      where: { caseId: s.c.id },
      _count: true,
    });
    const c = s.c;
    const caseRec: CopilotRecord = {
      ref: c.code,
      kind: 'CASE',
      source: 'CASE',
      untrusted: true,
      caseId: c.id,
      targetId: c.id,
      label: c.title,
      at: c.createdAt.toISOString(),
      lat: null,
      lon: null,
      text: clip(
        [
          `Case ${c.code}: "${c.title}". Status ${c.status}. Police station ${c.policeStation}.`,
          c.firNumber ? `FIR ${c.firNumber}.` : 'No FIR number recorded.',
          c.offenceSections.length
            ? `Offence sections as entered: ${c.offenceSections.join(', ')}.`
            : '',
          c.description ? `Description: ${c.description}` : '',
          `Opened ${ist(c.createdAt)}. ${evs.length} evidence item(s); ${
            tasks.filter((t) => t.status === 'OPEN').length
          } open task(s) of ${tasks.length}; correlation suggestions: ${
            sugg.map((g) => `${g._count} ${g.status.toLowerCase()}`).join(', ') || 'none'
          }.`,
        ]
          .filter(Boolean)
          .join(' '),
      ),
    };
    return [caseRec, ...evs.slice(0, 30).map((e) => this.evidenceRecord(e))];
  }

  private async timeline(s: Scope, i: CopilotToolInput): Promise<CopilotRecord[]> {
    const from = i.from ? new Date(i.from) : null;
    const to = i.to ? new Date(i.to) : null;
    const inWindow = (d: Date | null | undefined) => {
      if (!d) return false;
      if (from && d < from) return false;
      if (to && d > to) return false;
      if (i.dayFrom && i.dayTo) {
        const m = minuteOfDayIst(d);
        const a = hhmm(i.dayFrom);
        const b = hhmm(i.dayTo);
        return a <= b ? m >= a && m <= b : m >= a || m <= b;
      }
      return true;
    };
    const evs = await this.items(s);
    const out: CopilotRecord[] = evs
      .filter((e) => inWindow(e.metadata?.capturedAt))
      .map((e) => this.evidenceRecord(e));
    const ids = evs.map((e) => e.id);
    const events = ids.length
      ? await this.db.custodyEvent.findMany({
          where: { evidenceId: { in: ids } },
          orderBy: { occurredAt: 'asc' },
        })
      : [];
    const codeOf = new Map(evs.map((e) => [e.id, e]));
    for (const ev of events.filter((x) => inWindow(x.occurredAt))) {
      const item = codeOf.get(ev.evidenceId);
      if (!item) continue;
      out.push({
        ref: item.code,
        kind: 'EVIDENCE',
        source: 'CUSTODY',
        untrusted: false,
        caseId: item.caseId,
        targetId: item.id,
        label: `${item.title}: ${ev.type}`,
        at: ev.occurredAt.toISOString(),
        lat: null,
        lon: null,
        text: `Custody event ${ev.type} on ${item.code} at ${ist(ev.occurredAt)} (ledger time) by ${ev.actorOrg} ${ev.actorRole}${
          ev.toOrg ? ` to ${ev.toOrg}` : ''
        }. Ledger tx ${ev.ledgerTxId.slice(0, 16)}….`,
      });
    }
    return out
      .sort((a, b) => (a.at ?? '').localeCompare(b.at ?? ''))
      .slice(0, Math.max(i.limit, 40));
  }

  /** Lexical search (term overlap with stop-words removed, plus normalized exact matches) over permitted text. */
  private async search(s: Scope, query: string, limit: number): Promise<CopilotRecord[]> {
    const terms = [
      ...new Set(
        query
          .toLowerCase()
          .split(/[^\p{L}\p{N}-]+/u)
          .filter((t) => t.length > 1 && !STOP.has(t))
          .map(stem),
      ),
    ];
    if (!terms.length) return [];
    const evs = await this.items(s);
    const { rows, withheld } = await this.texts(s, evs);
    const byId = new Map(evs.map((e) => [e.id, e]));
    const tasks = await this.db.task.findMany({ where: { caseId: s.c.id } });
    const candidates: CopilotRecord[] = [
      ...evs.map((e) => this.evidenceRecord(e)),
      ...rows.flatMap((r) => {
        const ev = byId.get(r.evidenceId);
        return ev
          ? [this.textRecord(ev, r.kind as (typeof TEXT_KINDS)[number], r.text, r.content)]
          : [];
      }),
      ...tasks.map((t) => this.taskRecord(t)),
    ];
    const normTerms = terms.map(norm).filter((t) => t.length >= 4);
    const scored = candidates
      .map((r) => {
        const low = r.text.toLowerCase();
        const n = norm(r.text);
        let score = 0;
        for (const t of terms) if (low.includes(t)) score += 1;
        for (const t of normTerms) if (n.includes(t)) score += 2;
        return { r, score };
      })
      .filter((x) => x.score > 0)
      .sort((a, b) => b.score - a.score)
      .slice(0, limit)
      .map((x) => x.r);
    const hit = new Set(scored.map((r) => r.targetId));
    for (const id of withheld) {
      const ev = byId.get(id);
      if (ev && hit.has(ev.id)) scored.push(this.withheldRecord(ev));
    }
    return scored;
  }

  private async findEntity(s: Scope, value: string, limit: number): Promise<CopilotRecord[]> {
    const want = norm(value);
    if (want.length < 3) return [];
    const evs = await this.items(s);
    const { rows } = await this.texts(s, evs);
    const byId = new Map(evs.map((e) => [e.id, e]));
    const out: CopilotRecord[] = [];
    for (const e of evs) {
      const r = this.evidenceRecord(e);
      if (norm(r.text).includes(want)) out.push(r);
    }
    for (const r of rows) {
      const ev = byId.get(r.evidenceId);
      if (!ev) continue;
      const rec = this.textRecord(ev, r.kind as (typeof TEXT_KINDS)[number], r.text, r.content);
      if (norm(rec.text).includes(want)) out.push(rec);
    }
    const tasks = await this.db.task.findMany({ where: { caseId: s.c.id } });
    for (const t of tasks) {
      const rec = this.taskRecord(t);
      if (norm(rec.text).includes(want)) out.push(rec);
    }
    return out.slice(0, limit);
  }

  private async one(s: Scope, ref: string): Promise<Ev> {
    const ev = await this.db.evidence.findFirst({
      where: { code: ref.trim().toUpperCase(), caseId: s.c.id },
      include: { metadata: true },
    });
    // Another case's item looks exactly like a missing one.
    if (!ev || !can(s.actor, 'evidence.viewMeta', this.itemCtx(s, ev)).allow)
      throw new Problem(404, 'NOT_FOUND', 'Evidence not found in this case');
    return ev;
  }

  private async evidence(s: Scope, ref: string): Promise<CopilotRecord[]> {
    const ev = await this.one(s, ref);
    const { rows, withheld } = await this.texts(s, [ev]);
    return [
      this.evidenceRecord(ev),
      ...rows.map((r) =>
        this.textRecord(ev, r.kind as (typeof TEXT_KINDS)[number], r.text, r.content),
      ),
      ...(withheld.size ? [this.withheldRecord(ev)] : []),
    ];
  }

  private async custody(s: Scope, ref: string): Promise<CopilotRecord[]> {
    const ev = await this.one(s, ref);
    const events = await this.db.custodyEvent.findMany({
      where: { evidenceId: ev.id },
      orderBy: { seq: 'asc' },
    });
    return [
      this.evidenceRecord(ev),
      ...events.map((x): CopilotRecord => ({
        ref: ev.code,
        kind: 'EVIDENCE',
        source: 'CUSTODY',
        untrusted: false,
        caseId: ev.caseId,
        targetId: ev.id,
        label: `${ev.title}: ${x.type}`,
        at: x.occurredAt.toISOString(),
        lat: null,
        lon: null,
        text: `Custody #${x.seq} ${x.type} on ${ev.code} at ${ist(x.occurredAt)} (ledger time) by ${x.actorOrg} ${x.actorRole}${
          x.fromOrg ? ` from ${x.fromOrg}` : ''
        }${x.toOrg ? ` to ${x.toOrg}` : ''}. Ledger tx ${x.ledgerTxId.slice(0, 16)}….`,
      })),
    ];
  }

  private async correlations(s: Scope, ref?: string): Promise<CopilotRecord[]> {
    let rows = await this.db.correlationSuggestion.findMany({
      where: { caseId: s.c.id },
      orderBy: { confidence: 'desc' },
      take: 200,
    });
    if (ref) {
      const r = ref.trim().toUpperCase();
      rows = rows.filter((x) => correlationRef(x.id).toUpperCase() === r);
      if (!rows.length) throw new Problem(404, 'NOT_FOUND', 'Correlation not found in this case');
    }
    const evs = await this.items(s);
    const byId = new Map(evs.map((e) => [e.id, e]));
    return rows.slice(0, ref ? 1 : 15).flatMap((x): CopilotRecord[] => {
      const a = byId.get(x.aId);
      const b = byId.get(x.bId);
      if (!a || !b) return [];
      const reasons = Array.isArray(x.reasons)
        ? (x.reasons as unknown[])
            .map((r) => (typeof r === 'string' ? r : String((r as { text?: unknown })?.text ?? '')))
            .filter(Boolean)
        : [];
      return [
        {
          ref: correlationRef(x.id),
          kind: 'CORRELATION',
          source: 'CORRELATION',
          untrusted: false,
          caseId: x.caseId,
          targetId: x.id,
          label: `${a.code} ↔ ${b.code}`,
          at: x.createdAt.toISOString(),
          lat: null,
          lon: null,
          text: clip(
            `Correlation ${correlationRef(x.id)} between ${a.code} ("${a.title}") and ${b.code} ("${b.title}"): ` +
              `suggested ${x.relation} at confidence ${x.confidence.toFixed(2)} by ${x.engine} ${x.modelVersion}. ` +
              `Review status ${x.status}${x.reviewLabel ? ` (labelled ${x.reviewLabel})` : ''}. ` +
              (reasons.length ? `Reasons: ${reasons.join('; ')}.` : 'No reasons recorded.'),
          ),
        },
      ];
    });
  }

  private async tasks(s: Scope): Promise<CopilotRecord[]> {
    const tasks = await this.db.task.findMany({
      where: { caseId: s.c.id },
      orderBy: { createdAt: 'asc' },
    });
    return tasks.map((t) => this.taskRecord(t));
  }

  private async searchLegal(query: string, limit: number): Promise<CopilotRecord[]> {
    if (query.trim().length < 2) return [];
    // A section the question names ("BNS 106", "IPC §304A") is looked up exactly and comes first.
    const named: CopilotRecord[] = [];
    for (const m of query.matchAll(NAMED_SECTION)) {
      const act = (m[1] ?? '').toUpperCase();
      const section = (m[2] ?? '').toUpperCase();
      try {
        const s = await this.legal.section(act, section);
        const maps = [...s.mapsFrom, ...s.mapsTo].map((x) => `${x.act} ${x.section}`);
        named.push({
          ref: s.citation,
          kind: 'LEGAL',
          source: 'LEGAL',
          untrusted: false,
          caseId: null,
          targetId: null,
          label: s.title,
          at: null,
          lat: null,
          lon: null,
          text: clip(
            `${s.citation} "${s.title}" (${s.source.sourceKey}, ${s.source.versionNote}): ${s.parts
              .map((p) => (p.subsection ? `(${p.subsection}) ${p.text}` : p.text))
              .join(' ')}${maps.length ? ` Corresponding sections: ${maps.join(', ')}.` : ''}`,
          ),
        });
      } catch {
        // Not in the ingested corpus: the answer says "not found" rather than quoting a near miss.
      }
      if (named.length >= 3) break;
    }
    // A named section answers the question on its own; one missing from the corpus gives no records.
    if ([...query.matchAll(NAMED_SECTION)].length) return named;
    const { items } = await this.legal.search({ q: query, limit: Math.min(limit, 8) });
    return items.map((h): CopilotRecord => ({
      ref: h.citation,
      kind: 'LEGAL',
      source: 'LEGAL',
      untrusted: false,
      caseId: null,
      targetId: null,
      label: h.title,
      at: null,
      lat: null,
      lon: null,
      text: clip(
        `${h.citation} "${h.title}" (${h.source.sourceKey}, ${h.source.versionNote}): ${h.excerpt.replace(/[⟦⟧]/g, '')}`,
      ),
    }));
  }
}
