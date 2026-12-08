import {
  askCopilotStream,
  getGetCaseMapQueryKey,
  getListCaseTasksQueryKey,
  useCreateCopilotSession,
  useCreateTask,
  type CopilotAction,
  type CopilotAnswer,
  type CopilotCitation,
  type CopilotMessage,
  type CopilotSegment,
} from '@lawvault/api-client-ts';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { Link, useNavigate } from '@tanstack/react-router';
import { BookOpenText, ClipboardPlus, Send, Sparkles, X } from 'lucide-react';
import { useState } from 'react';
import { TruthTag } from '@/components/ds/TruthTag';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent } from '@/components/ui/dialog';
import { Kbd } from '@/components/ui/kbd';
import { useUi } from '@/app/ui-store';
import { errorMessage } from '@/features/auth/errors';
import { cn } from '@/lib/cn';

const STAGE: Record<'RETRIEVING' | 'GENERATING' | 'VERIFYING', string> = {
  RETRIEVING: 'Searching this case’s records…',
  GENERATING: 'Writing an answer…',
  VERIFYING: 'Checking every citation…',
};

const ENGINE: Record<CopilotAnswer['engine'], string> = {
  OLLAMA: 'Local AI',
  ANTHROPIC: 'External AI',
  EXTRACTIVE: 'No model · quoted records',
};

const EXAMPLES = [
  'Give me a briefing on this case',
  'What happened between 14:00 and 15:00?',
  'What should we do next?',
];

type Turn =
  | { kind: 'question'; id: string; text: string }
  | { kind: 'answer'; id: string; answer: CopilotAnswer }
  | { kind: 'error'; id: string; text: string };

/**
 * Grounded copilot (spec §16, §19 CopilotPanel). Read-only: it answers from this case's records the user may read,
 * every fact carries a checked citation, and proposals are buttons that go through the normal screens and a
 * confirmation. All text is rendered as plain text.
 */
export function CopilotPanel({ caseId, caseCode }: { caseId: string; caseCode: string }) {
  const close = useUi((s) => s.setCopilotOpen);
  const [sessionId, setSessionId] = useState<string | null>(null);
  const [idemKey] = useState(() => crypto.randomUUID());
  const createSession = useCreateCopilotSession({
    request: { headers: { 'Idempotency-Key': idemKey } },
  });
  const [turns, setTurns] = useState<Turn[]>([]);
  const [stage, setStage] = useState<keyof typeof STAGE | null>(null);
  const [question, setQuestion] = useState('');

  const ask = useMutation({
    mutationFn: async (q: string) => {
      const sid = sessionId ?? (await createSession.mutateAsync({ data: { caseId } })).id;
      setSessionId(sid);
      let answered: CopilotMessage | null = null;
      let failed: string | null = null;
      await askCopilotStream(sid, q, (e) => {
        if (e.type === 'status') setStage(e.stage);
        else if (e.type === 'answer') answered = e.message;
        else failed = e.title;
      });
      if (failed) throw new Error(failed);
      return answered as CopilotMessage | null;
    },
    onMutate: (q) =>
      setTurns((t) => [...t, { kind: 'question', id: crypto.randomUUID(), text: q }]),
    onSuccess: (m) =>
      setTurns((t) =>
        m?.answer
          ? [...t, { kind: 'answer', id: m.id, answer: m.answer }]
          : [...t, { kind: 'error', id: crypto.randomUUID(), text: 'No answer was returned.' }],
      ),
    onError: (e) =>
      setTurns((t) => [
        ...t,
        {
          kind: 'error',
          id: crypto.randomUUID(),
          text: e instanceof Error && !('status' in e) ? e.message : errorMessage(e),
        },
      ]),
    onSettled: () => setStage(null),
  });

  const submit = (q = question) => {
    const text = q.trim();
    if (text.length < 2 || ask.isPending) return;
    setQuestion('');
    ask.mutate(text);
  };

  return (
    <aside
      aria-label="Copilot"
      className="raised flex h-full w-[26rem] shrink-0 flex-col border-l border-line-subtle"
    >
      <header className="flex items-start justify-between gap-3 border-b border-line-subtle p-4">
        <div className="flex flex-col gap-1">
          <h2 className="flex items-center gap-2 text-title">
            <Sparkles aria-hidden className="size-4 text-truth-suggested" /> Copilot
          </h2>
          <p className="text-caption text-text-secondary">
            Read-only. Answers only from <span className="font-mono">{caseCode}</span> records you
            may see. Leads to check, not findings.
          </p>
        </div>
        <Button variant="ghost" size="icon" aria-label="Close copilot" onClick={() => close(false)}>
          <X aria-hidden />
        </Button>
      </header>

      <div className="flex flex-1 flex-col gap-4 overflow-y-auto p-4" aria-live="polite">
        {turns.length === 0 && (
          <div className="flex flex-col gap-2">
            <p className="text-body-s text-text-secondary">Try asking:</p>
            {EXAMPLES.map((x) => (
              <Button
                key={x}
                variant="secondary"
                size="sm"
                className="justify-start"
                onClick={() => submit(x)}
              >
                {x}
              </Button>
            ))}
          </div>
        )}
        {turns.map((t) =>
          t.kind === 'question' ? (
            <p
              key={t.id}
              className="self-end rounded-card bg-bg-overlay px-3 py-2 text-body-s text-text-primary"
            >
              {t.text}
            </p>
          ) : t.kind === 'error' ? (
            <p key={t.id} role="alert" className="text-body-s text-state-mismatch">
              {t.text}
            </p>
          ) : (
            <AnswerView key={t.id} a={t.answer} caseId={caseId} />
          ),
        )}
        {stage && (
          <p role="status" className="text-caption text-text-secondary">
            {STAGE[stage]}
          </p>
        )}
      </div>

      <form
        className="flex flex-col gap-2 border-t border-line-subtle p-4"
        onSubmit={(e) => {
          e.preventDefault();
          submit();
        }}
      >
        <label htmlFor="copilot-q" className="sr-only">
          Ask about this case
        </label>
        <textarea
          id="copilot-q"
          rows={2}
          maxLength={1000}
          placeholder="Ask about this case…"
          className="w-full resize-none rounded-input border border-line-strong bg-bg-sunken px-3 py-2 text-body"
          value={question}
          onChange={(e) => setQuestion(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter' && !e.shiftKey) {
              e.preventDefault();
              submit();
            }
          }}
        />
        <div className="flex items-center justify-between">
          <span className="text-caption text-text-secondary">
            <Kbd>⌘J</Kbd> to close
          </span>
          <Button type="submit" size="sm" disabled={ask.isPending || question.trim().length < 2}>
            <Send aria-hidden /> Ask
          </Button>
        </div>
      </form>
    </aside>
  );
}

const TRUTH: Record<CopilotSegment['truth'], { level: 'observed' | 'suggested'; label: string }> = {
  FACT: { level: 'observed', label: 'From records' },
  INFERENCE: { level: 'suggested', label: 'Inference' },
  SUGGESTION: { level: 'suggested', label: 'Suggestion' },
};

export function AnswerView({ a, caseId }: { a: CopilotAnswer; caseId: string }) {
  const byRef = new Map(a.citations.map((c) => [c.ref, c]));
  return (
    <article className="flex flex-col gap-3 rounded-card border border-line-subtle p-3">
      {a.legal && (
        <p className="flex items-start gap-2 rounded-input border border-state-pending/60 p-2 text-caption text-text-secondary">
          <BookOpenText aria-hidden className="mt-0.5 size-3.5 shrink-0" />
          Legal reference from the ingested official text. Not legal advice: confirm with counsel
          before relying on it.
        </p>
      )}
      <ul className="flex flex-col gap-2">
        {a.segments.map((s, i) => (
          <li key={i} className="flex flex-col gap-1">
            <p className={cn('text-body-s', a.notFound && 'text-text-secondary')}>{s.text}</p>
            <div className="flex flex-wrap items-center gap-1.5">
              {!a.notFound && (
                <TruthTag level={TRUTH[s.truth].level} label={TRUTH[s.truth].label} />
              )}
              {s.citations.map((r) => {
                const c = byRef.get(r);
                return c ? <CitationChip key={r} c={c} caseId={caseId} /> : null;
              })}
            </div>
          </li>
        ))}
      </ul>
      {a.actions.length > 0 && (
        <div className="flex flex-wrap gap-2 border-t border-line-subtle pt-2">
          {a.actions.map((x, i) => (
            <ActionButton key={i} x={x} caseId={caseId} />
          ))}
        </div>
      )}
      <p className="text-caption text-text-secondary">
        <span className={cn(a.external && 'font-medium text-state-pending')}>
          {ENGINE[a.engine]}
        </span>
        {a.engine !== 'EXTRACTIVE' && <> · {a.model}</>}
        {a.dropped > 0 && <> · {a.dropped} unsupported sentence(s) removed by the citation check</>}
      </p>
    </article>
  );
}

function CitationChip({ c, caseId }: { c: CopilotCitation; caseId: string }) {
  const cls =
    'inline-flex h-6 items-center rounded-full border border-line-strong px-2 font-mono text-caption text-text-primary hover:border-brand-brass';
  if (c.kind === 'EVIDENCE' && c.targetId)
    return (
      <Link
        to="/evidence/$evidenceId"
        params={{ evidenceId: c.targetId }}
        className={cls}
        title={c.label}
      >
        {c.ref}
      </Link>
    );
  if (c.kind === 'LEGAL')
    return (
      <Link to="/legal" className={cls} title={c.label}>
        {c.ref}
      </Link>
    );
  return (
    <Link to="/cases/$caseId" params={{ caseId }} className={cls} title={c.label}>
      {c.ref}
    </Link>
  );
}

function ActionButton({ x, caseId }: { x: CopilotAction; caseId: string }) {
  const navigate = useNavigate();
  if (x.kind === 'OPEN_EVIDENCE')
    return (
      <Button
        size="sm"
        variant="secondary"
        onClick={() =>
          void navigate({ to: '/evidence/$evidenceId', params: { evidenceId: x.evidenceId } })
        }
      >
        {x.label}
      </Button>
    );
  if (x.kind === 'REVIEW_CORRELATION')
    return (
      <Button
        size="sm"
        variant="secondary"
        onClick={() => void navigate({ to: '/cases/$caseId', params: { caseId } })}
      >
        {x.label}
      </Button>
    );
  return <CreateTaskAction x={x} caseId={caseId} />;
}

/** A proposed task is created only after the user reviews it here; nothing is created by the copilot itself. */
function CreateTaskAction({
  x,
  caseId,
}: {
  x: Extract<CopilotAction, { kind: 'CREATE_TASK' }>;
  caseId: string;
}) {
  const qc = useQueryClient();
  const [open, setOpen] = useState(false);
  const [done, setDone] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [key, setKey] = useState(() => crypto.randomUUID());
  const create = useCreateTask({ request: { headers: { 'Idempotency-Key': key } } });
  const located = x.lat !== null && x.lon !== null;

  const confirm = async () => {
    if (x.lat === null || x.lon === null) return;
    setError(null);
    try {
      await create.mutateAsync({
        id: caseId,
        data: {
          title: x.title,
          kind: 'GENERAL',
          radiusM: 100,
          lat: x.lat,
          lon: x.lon,
          ...(x.instructions ? { instructions: x.instructions } : {}),
        },
      });
      setDone(true);
      setOpen(false);
      setKey(crypto.randomUUID());
      await Promise.all([
        qc.invalidateQueries({ queryKey: getListCaseTasksQueryKey(caseId) }),
        qc.invalidateQueries({ queryKey: getGetCaseMapQueryKey(caseId) }),
      ]);
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  if (done) return <span className="text-caption text-state-verified">Task created</span>;
  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <Button size="sm" variant="secondary" onClick={() => setOpen(true)}>
        <ClipboardPlus aria-hidden /> {x.label}
      </Button>
      <DialogContent
        title="Create this task?"
        description="Proposed by the copilot. Check it before creating; you can edit it later on the case map."
        footer={
          <>
            <Button variant="ghost" onClick={() => setOpen(false)}>
              Cancel
            </Button>
            {located ? (
              <Button disabled={create.isPending} onClick={() => void confirm()}>
                {create.isPending ? 'Creating…' : 'Create task'}
              </Button>
            ) : (
              <Button asChild>
                <Link to="/cases/$caseId" params={{ caseId }}>
                  Place it on the case map
                </Link>
              </Button>
            )}
          </>
        }
      >
        <dl className="grid gap-2 text-body-s">
          <dt className="text-text-secondary">Title</dt>
          <dd>{x.title}</dd>
          {x.instructions && (
            <>
              <dt className="text-text-secondary">Instructions</dt>
              <dd>{x.instructions}</dd>
            </>
          )}
          <dt className="text-text-secondary">Area</dt>
          <dd>
            {located
              ? `${x.lat?.toFixed(5)}, ${x.lon?.toFixed(5)} within 100 m (from ${x.basedOn ?? 'the cited record'}; a location claim)`
              : 'The cited record has no location. Place the task on the case map instead.'}
          </dd>
        </dl>
        {error && (
          <p role="alert" className="text-body-s text-state-mismatch">
            {error}
          </p>
        )}
      </DialogContent>
    </Dialog>
  );
}
