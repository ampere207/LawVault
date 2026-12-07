import {
  getGetSec63CertificateQueryKey,
  useGetSec63Certificate,
  useSaveSec63Certificate,
  type Sec63Certificate,
  type Sec63Field,
  type Sec63Part,
  type Sec63Status,
} from '@lawvault/api-client-ts';
import { useQueryClient } from '@tanstack/react-query';
import { FileSignature, Sparkles } from 'lucide-react';
import { useState } from 'react';
import { HashGlyph } from '@/components/ds/HashGlyph';
import { Button } from '@/components/ui/button';
import { errorMessage } from '@/features/auth/errors';
import { Loading, ProblemState } from '@/features/cases/states';
import { cn } from '@/lib/cn';
import { formatInstant } from '@/lib/format';

type Values = { text: Record<string, string>; ticks: Record<string, string[]> };

const PARTS: Array<[Sec63Part, string]> = [
  ['A', 'Part A · party'],
  ['B', 'Part B · expert'],
];

/** BSA s.63 Schedule certificate for one item (spec §14.5). The person signs on paper; LawVault never signs. */
export function Sec63Panel({ evidenceId }: { evidenceId: string }) {
  const [part, setPart] = useState<Sec63Part>('A');
  return (
    <section
      aria-label="Section 63 certificate"
      className="raised rounded-card border border-line-subtle"
    >
      <div className="flex items-center justify-between gap-2 border-b border-line-subtle px-4 pt-3">
        <h2 className="flex items-center gap-2 pb-2 font-semibold">
          <FileSignature aria-hidden className="size-4" /> BSA s.63 certificate
        </h2>
        <div role="tablist" aria-label="Certificate part" className="flex gap-1">
          {PARTS.map(([p, label]) => (
            <button
              key={p}
              type="button"
              role="tab"
              aria-selected={part === p}
              onClick={() => setPart(p)}
              className={cn(
                '-mb-px border-b-2 px-3 py-2 text-body-s',
                part === p
                  ? 'border-brand-brass font-semibold text-text-primary'
                  : 'border-transparent text-text-secondary hover:text-text-primary',
              )}
            >
              {label}
            </button>
          ))}
        </div>
      </div>
      <PartView key={part} evidenceId={evidenceId} part={part} />
    </section>
  );
}

function PartView({ evidenceId, part }: { evidenceId: string; part: Sec63Part }) {
  const q = useGetSec63Certificate(evidenceId, part);
  if (q.isPending) return <Loading label="Loading certificate" rows={6} />;
  if (q.isError)
    return (
      <ProblemState error={q.error} what="this certificate" onRetry={() => void q.refetch()} />
    );
  // Re-mount the editor whenever a new version arrives so it starts from what was saved.
  return <Editor key={q.data.latest?.version ?? 0} c={q.data} />;
}

function startValues(c: Sec63Certificate): Values {
  if (c.latest) return { text: { ...c.latest.fields.text }, ticks: { ...c.latest.fields.ticks } };
  const v: Values = { text: {}, ticks: {} };
  for (const f of c.fields) {
    if (f.suggested?.text != null) v.text[f.key] = f.suggested.text;
    if (f.suggested?.ticks != null) v.ticks[f.key] = [...f.suggested.ticks];
  }
  return v;
}

function isFilled(f: Sec63Field, v: Values) {
  return f.type === 'multi' ? (v.ticks[f.key]?.length ?? 0) > 0 : !!v.text[f.key]?.trim();
}

function isNeeded(f: Sec63Field, v: Values) {
  if (isFilled(f, v)) return false;
  if (f.required) return true;
  return Object.entries(f.requiredWhen ?? {}).some(([other, opt]) => v.ticks[other]?.includes(opt));
}

function isSuggested(f: Sec63Field, v: Values) {
  const s = f.suggested;
  if (!s) return false;
  return f.type === 'multi'
    ? JSON.stringify(s.ticks ?? []) === JSON.stringify(v.ticks[f.key] ?? [])
    : s.text === (v.text[f.key] ?? '');
}

function Editor({ c }: { c: Sec63Certificate }) {
  const qc = useQueryClient();
  const [values, setValues] = useState<Values>(() => startValues(c));
  const [key, setKey] = useState(() => crypto.randomUUID());
  const save = useSaveSec63Certificate({ request: { headers: { 'Idempotency-Key': key } } });
  const [error, setError] = useState<string | null>(null);
  const byKey = new Map(c.fields.map((f) => [f.key, f]));
  const needed = c.fields.filter((f) => isNeeded(f, values));
  const readOnly = !c.canEdit;

  const setText = (k: string, v: string) =>
    setValues((s) => ({ ...s, text: { ...s.text, [k]: v } }));
  const toggle = (k: string, opt: string) =>
    setValues((s) => {
      const cur = s.ticks[k] ?? [];
      return {
        ...s,
        ticks: {
          ...s.ticks,
          [k]: cur.includes(opt) ? cur.filter((o) => o !== opt) : [...cur, opt],
        },
      };
    });

  const submit = async (status: Sec63Status) => {
    setError(null);
    try {
      // Empty text fields are left out rather than saved as blanks.
      const text = Object.fromEntries(Object.entries(values.text).filter(([, v]) => v.trim()));
      await save.mutateAsync({
        id: c.evidenceId,
        part: c.part,
        data: {
          fields: { text, ticks: values.ticks },
          status,
          baseVersion: c.latest?.version ?? 0,
        },
      });
      setKey(crypto.randomUUID());
      await qc.invalidateQueries({
        queryKey: getGetSec63CertificateQueryKey(c.evidenceId, c.part),
      });
    } catch (e) {
      setError(errorMessage(e));
    }
  };

  return (
    <div className="flex flex-col">
      <p className="flex items-start gap-2 border-b border-line-subtle bg-truth-suggested/10 p-4 text-body-s">
        <Sparkles aria-hidden className="mt-0.5 size-4 shrink-0 text-truth-suggested" />
        {c.notice}
      </p>
      {c.latest && (
        <p className="flex flex-wrap items-center gap-2 border-b border-line-subtle px-4 py-2 text-caption text-text-secondary">
          <span
            className={cn(
              'rounded-input border px-2 py-0.5 font-medium',
              c.latest.status === 'FINAL'
                ? 'border-state-verified text-state-verified'
                : 'border-line-strong',
            )}
          >
            {c.latest.status === 'FINAL' ? 'Ready to sign' : 'Draft'} · v{c.latest.version}
          </span>
          saved by {c.latest.author?.name ?? 'unknown'} · {formatInstant(c.latest.createdAt)}
          <HashGlyph sha256={c.latest.contentSha256} size="sm" />
        </p>
      )}
      <article
        aria-label={`${c.template.title} text`}
        className="flex flex-col gap-3 p-4 text-body leading-relaxed"
      >
        <header className="text-center">
          {c.template.heading.map((h) => (
            <p key={h} className="font-semibold">
              {h}
            </p>
          ))}
          <p className="mt-2 font-semibold">{c.template.title}</p>
          <p className="text-body-s">{c.template.filledBy}</p>
        </header>
        {c.template.lines.map((line, i) => (
          <Line
            key={i}
            line={line}
            byKey={byKey}
            values={values}
            readOnly={readOnly}
            onText={setText}
            onTick={toggle}
          />
        ))}
      </article>
      <footer className="flex flex-col gap-3 border-t border-line-subtle p-4">
        <p className="text-caption text-text-secondary">
          Transcribed from {c.template.reference} (source{' '}
          <span className="font-mono">{c.template.sourceKey}</span>, template{' '}
          <span className="font-mono">{c.template.version}</span>). Dashed violet fields are
          suggestions from LawVault records; amber fields still need the signer.
        </p>
        {!readOnly && needed.length > 0 && (
          <p className="text-body-s text-state-pending">
            Still needed before it can be marked ready to sign:{' '}
            {needed.map((f) => f.label).join(', ')}.
          </p>
        )}
        {readOnly && (
          <p className="text-body-s text-text-secondary">
            {c.part === 'A'
              ? 'Part A is prepared by the police case team.'
              : 'Part B is prepared by the FSL expert holding the item.'}{' '}
            You can read it but not change it.
          </p>
        )}
        {error && (
          <p role="alert" className="text-body-s text-state-mismatch">
            {error}
          </p>
        )}
        {!readOnly && (
          <div className="flex flex-wrap gap-2">
            <Button
              variant="secondary"
              disabled={save.isPending}
              onClick={() => void submit('DRAFT')}
            >
              Save draft
            </Button>
            <Button
              disabled={save.isPending || needed.length > 0}
              onClick={() => void submit('FINAL')}
            >
              {save.isPending ? 'Saving…' : 'Mark ready to sign'}
            </Button>
          </div>
        )}
        <Context c={c} />
      </footer>
    </div>
  );
}

const PLACEHOLDER = /\{([a-zA-Z]+)\}/g;

function Line(p: {
  line: string;
  byKey: Map<string, Sec63Field>;
  values: Values;
  readOnly: boolean;
  onText: (k: string, v: string) => void;
  onTick: (k: string, opt: string) => void;
}) {
  const parts: React.ReactNode[] = [];
  let at = 0;
  for (const m of p.line.matchAll(PLACEHOLDER)) {
    if ((m.index ?? 0) > at) parts.push(p.line.slice(at, m.index));
    const f = p.byKey.get(m[1] ?? '');
    if (f) parts.push(<Blank key={`${f.key}-${m.index}`} f={f} {...p} />);
    at = (m.index ?? 0) + m[0].length;
  }
  if (at < p.line.length) parts.push(p.line.slice(at));
  return <p>{parts}</p>;
}

function Blank({
  f,
  values,
  readOnly,
  onText,
  onTick,
}: {
  f: Sec63Field;
  values: Values;
  readOnly: boolean;
  onText: (k: string, v: string) => void;
  onTick: (k: string, opt: string) => void;
}) {
  const needed = isNeeded(f, values);
  const suggested = isSuggested(f, values);
  const tone = needed
    ? 'border-state-pending bg-state-pending/10'
    : suggested
      ? 'border-dashed border-truth-suggested'
      : 'border-line-strong';
  const hint = f.suggested && suggested ? `Suggested: ${f.suggested.source}` : undefined;

  if (f.type === 'multi')
    return (
      <span
        role="group"
        aria-label={f.label}
        title={hint}
        className={cn(
          'my-1 flex flex-wrap gap-x-4 gap-y-1 rounded-input border px-3 py-2 text-body-s',
          tone,
        )}
      >
        {(f.options ?? []).map((o) => (
          <span key={o} className="inline-flex items-center gap-1.5">
            <input
              id={`${f.key}-${o}`}
              type="checkbox"
              checked={values.ticks[f.key]?.includes(o) ?? false}
              disabled={readOnly}
              onChange={() => onTick(f.key, o)}
              className="size-4 accent-brand-brass"
            />
            <label htmlFor={`${f.key}-${o}`}>{o}</label>
          </span>
        ))}
      </span>
    );

  const value = values.text[f.key] ?? '';
  if (readOnly)
    return (
      <span
        className={cn(
          'mx-1 inline-block min-w-24 border-b px-1',
          value ? 'border-line-strong' : 'hatched border-dashed',
        )}
      >
        {value || ' '}
      </span>
    );
  if (f.key === 'otherInfo')
    return (
      <textarea
        aria-label={f.label}
        title={hint}
        rows={3}
        value={value}
        onChange={(e) => onText(f.key, e.target.value)}
        className={cn(
          'my-1 block w-full rounded-input border bg-bg-sunken px-3 py-2 text-body-s',
          tone,
        )}
      />
    );
  return (
    <input
      aria-label={f.label}
      title={hint}
      value={value}
      placeholder={f.type === 'date' ? 'DD/MM/YYYY' : f.type === 'time' ? 'HH:MM' : ''}
      onChange={(e) => onText(f.key, e.target.value)}
      className={cn(
        'mx-1 inline-block h-8 rounded-input border bg-bg-sunken px-2 align-baseline text-body-s',
        f.key === 'hashValue' ? 'w-full font-mono' : f.type === 'text' ? 'w-56' : 'w-28',
        tone,
      )}
    />
  );
}

function Context({ c }: { c: Sec63Certificate }) {
  return (
    <details className="rounded-card border border-line-subtle">
      <summary className="cursor-pointer px-3 py-2 text-body-s font-medium">
        Facts on record for the signer ({c.context.length})
      </summary>
      <dl className="grid gap-x-4 gap-y-2 px-3 pb-3 text-body-s md:grid-cols-[10rem_1fr]">
        {c.context.map((x) => (
          <div key={x.label} className="contents">
            <dt className="text-text-secondary">{x.label}</dt>
            <dd>
              <span className="font-mono text-caption">{x.value}</span>
              <span className="block text-caption text-text-secondary">{x.source}</span>
            </dd>
          </div>
        ))}
      </dl>
    </details>
  );
}
