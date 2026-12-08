import { Injectable, Logger } from '@nestjs/common';
import type { z } from 'zod';
import { Problem, problems } from '../../common/problem';
import type {
  CopilotAnswerSchema,
  CopilotMessageSchema,
  CopilotStreamEventSchema,
} from '../../contracts/copilot';
import type { CopilotMessage, CopilotSession } from '../../generated/prisma/client';
import { uuidv7 } from '../../infra/ids';
import { PrismaService } from '../../infra/prisma.service';
import type { Actor } from '../../policy/policy';
import { AuditService } from '../audit/audit.service';
import { actorFields, CaseAccess, type Meta } from '../cases/case-access.service';
import { OrchestratorClient } from './orchestrator.client';
import { ScopeTokens } from './scope-token';
import { correlationRef, taskRef } from './tools.service';

type Answer = z.infer<typeof CopilotAnswerSchema>;
type Message = z.infer<typeof CopilotMessageSchema>;
type StreamEvent = z.infer<typeof CopilotStreamEventSchema>;

/**
 * Copilot conversations (spec §16). Each question is authorized again (`copilot.query` on the session's case), a
 * short-lived scope token naming only that case goes to the AI orchestrator, and the verified answer it returns is
 * checked once more here: every citation and every proposed action must point into this case (or the legal
 * corpus), otherwise it is removed and counted as a blocked isolation breach. Question and answer text are stored
 * with the conversation but never logged or audited.
 */
@Injectable()
export class CopilotService {
  private readonly log = new Logger(CopilotService.name);

  constructor(
    private readonly db: PrismaService,
    private readonly access: CaseAccess,
    private readonly audit: AuditService,
    private readonly tokens: ScopeTokens,
    private readonly orchestrator: OrchestratorClient,
  ) {}

  async create(actor: Actor, caseId: string, meta: Meta) {
    const { case: c } = await this.access.authorize(actor, 'copilot.query', caseId, meta);
    const s = await this.db.copilotSession.create({
      data: { id: uuidv7(), caseId: c.id, userId: actor.userId },
      include: { messages: true },
    });
    return this.view(s, c.code);
  }

  async get(actor: Actor, id: string, meta: Meta) {
    const s = await this.owned(actor, id);
    const { case: c } = await this.access.authorize(actor, 'copilot.query', s.caseId, meta);
    return this.view(s, c.code);
  }

  /**
   * Authorizes before anything is streamed (so refusals are ordinary problem responses), then runs the question.
   * `emit` receives the stream events; the returned promise settles when the answer has been stored.
   */
  async prepare(actor: Actor, id: string, meta: Meta) {
    const s = await this.owned(actor, id);
    const { case: c } = await this.access.authorize(actor, 'copilot.query', s.caseId, meta);
    return {
      run: (question: string, emit: (e: StreamEvent) => void) =>
        this.ask(actor, s, c.id, c.code, question, meta, emit),
    };
  }

  private async ask(
    actor: Actor,
    s: CopilotSession,
    caseId: string,
    caseCode: string,
    question: string,
    meta: Meta,
    emit: (e: StreamEvent) => void,
  ) {
    await this.db.copilotMessage.create({
      data: { id: uuidv7(), sessionId: s.id, role: 'USER', text: question, citedRefs: [] },
    });
    emit({ type: 'status', stage: 'RETRIEVING' });
    const scopeToken = await this.tokens.mint({
      sub: actor.userId,
      cases: [caseId],
      sid: s.id,
      mfa: actor.mfa,
    });
    const target = { resourceType: 'CopilotSession', resourceId: s.id, caseId };
    let out: Awaited<ReturnType<OrchestratorClient['answer']>>;
    try {
      out = await this.orchestrator.answer({ question, caseId, caseCode, scopeToken }, (stage) => {
        if (stage !== 'RETRIEVING') emit({ type: 'status', stage });
      });
    } catch (e) {
      await this.audit.record({
        ...actorFields(actor),
        action: 'copilot.query',
        ...target,
        result: 'ERROR',
        reason: e instanceof Problem ? e.code : 'COPILOT_FAILED',
        ...meta,
      });
      throw e;
    }
    const { answer, blocked } = await this.isolate(out.answer, caseId, caseCode);
    if (blocked)
      this.log.warn({ msg: 'copilot isolation guard removed citations', sessionId: s.id, blocked });
    const msg = await this.db.copilotMessage.create({
      data: {
        id: uuidv7(),
        sessionId: s.id,
        role: 'ASSISTANT',
        answer: answer as object,
        intent: answer.intent,
        engine: answer.engine,
        model: answer.model,
        citedRefs: answer.citations.map((x) => x.ref),
        latencyMs: answer.latencyMs,
      },
    });
    // Metadata only (spec §16.3): no question or answer text.
    this.log.log({
      msg: 'copilot answered',
      sessionId: s.id,
      caseId,
      intent: answer.intent,
      engine: answer.engine,
      model: answer.model,
      cited: answer.citations.map((x) => x.ref),
      dropped: answer.dropped,
      blocked,
      latencyMs: answer.latencyMs,
      promptTokens: out.tokens.prompt,
      completionTokens: out.tokens.completion,
    });
    await this.audit.record({
      ...actorFields(actor),
      action: 'copilot.query',
      ...target,
      result: 'ALLOW',
      reason: `INTENT_${answer.intent}`,
      ...meta,
    });
    emit({ type: 'answer', message: this.message(msg) });
  }

  /** Second line of defence after the orchestrator's post-verify: nothing outside this case survives. */
  async isolate(a: Answer, caseId: string, caseCode: string) {
    const evRefs = a.citations.filter((c) => c.kind === 'EVIDENCE').map((c) => c.ref);
    const [evs, tasks, corrs] = await Promise.all([
      evRefs.length
        ? this.db.evidence.findMany({
            where: { code: { in: evRefs }, caseId },
            select: { id: true, code: true },
          })
        : [],
      this.db.task.findMany({ where: { caseId }, select: { id: true } }),
      this.db.correlationSuggestion.findMany({ where: { caseId }, select: { id: true } }),
    ]);
    const okEvidence = new Map(evs.map((e) => [e.code, e.id]));
    const okTask = new Map(tasks.map((t) => [taskRef(t.id), t.id]));
    const okCorr = new Map(corrs.map((t) => [correlationRef(t.id), t.id]));
    const allowed = (c: Answer['citations'][number]) => {
      switch (c.kind) {
        case 'CASE':
          return c.ref === caseCode && c.targetId === caseId;
        case 'EVIDENCE':
          return okEvidence.get(c.ref) === c.targetId;
        case 'TASK':
          return okTask.get(c.ref) === c.targetId;
        case 'CORRELATION':
          return okCorr.get(c.ref) === c.targetId;
        case 'LEGAL':
          return c.targetId === null;
      }
    };
    const citations = a.citations.filter(allowed);
    const kept = new Set(citations.map((c) => c.ref));
    const segments = a.segments.filter((seg) => seg.citations.every((r) => kept.has(r)));
    const ids = new Set(citations.map((c) => c.targetId));
    const actions = a.actions.filter((x) =>
      x.kind === 'OPEN_EVIDENCE'
        ? ids.has(x.evidenceId)
        : x.kind === 'REVIEW_CORRELATION'
          ? ids.has(x.correlationId)
          : x.basedOn === null || kept.has(x.basedOn),
    );
    const blocked =
      a.citations.length -
      citations.length +
      (a.segments.length - segments.length) +
      (a.actions.length - actions.length);
    const notFound = a.notFound || segments.length === 0;
    return {
      answer: {
        ...a,
        citations,
        segments: notFound
          ? [{ text: 'Not found in available records.', truth: 'FACT' as const, citations: [] }]
          : segments,
        actions: notFound ? [] : actions,
        notFound,
      },
      blocked,
    };
  }

  private async owned(actor: Actor, id: string) {
    const s = await this.db.copilotSession.findUnique({
      where: { id },
      include: { messages: { orderBy: { createdAt: 'asc' } } },
    });
    // Someone else's conversation looks exactly like a missing one.
    if (!s || s.userId !== actor.userId) throw problems.notFound('Copilot session');
    return s;
  }

  private view(s: CopilotSession & { messages: CopilotMessage[] }, caseCode: string) {
    return {
      id: s.id,
      caseId: s.caseId,
      caseCode,
      createdAt: s.createdAt.toISOString(),
      messages: s.messages.map((m) => this.message(m)),
    };
  }

  private message(m: CopilotMessage): Message {
    return {
      id: m.id,
      role: m.role,
      text: m.text,
      answer: (m.answer as Answer | null) ?? null,
      createdAt: m.createdAt.toISOString(),
    };
  }
}
